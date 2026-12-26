require 'yaml'
require 'json'
Dir.chdir(__dir__)
args,providers,http,rules = {},{},{},[]
files=Dir['Override/*.stoverride'].sort
abort 'Empty Override directory' if files.empty?
files.each do |path|
  a=YAML.safe_load(File.read(path))
  name=File.basename(path,'.stoverride')
  raise name unless name==a['name'] && name.match?(/\A[a-zA-Z0-9]+\z/)
  unknown=a.keys-%w[name desc author icon homepage openUrl category date version arguments arguments-version rules http script-providers]
  raise unknown.inspect unless unknown.empty?
  raise "#{name} unsupported arguments-version" if (a.key?('arguments') || a.key?('arguments-version')) && a['arguments-version'] != 1
  rename={}
  a.fetch('arguments',{}).each do |k,v|
    id=name.downcase+'_'+k
    raise id if args.key?(id)
    rename[k]=id
    args[id]=v.merge('title'=>name+' · '+v.fetch('title'))
  end
  rewrite=lambda do |v|
    JSON.parse(JSON.generate(v).gsub(/\$\{args\.(\w+)\}/){'$'+'{args.'+rename.fetch($1)+'}'})
  end
  rules.concat(rewrite.call(a.fetch('rules',[])))
  a.fetch('script-providers',{}).each do |k,v|
    raise k if providers.key?(k) || v.keys!=['payload']
    providers[k]=v
  end
  a.fetch('http',{}).each do |k,v|
    raise k unless %w[mitm script mock body-rewrite].include?(k) && Array===v
    (http[k]||=[]).concat(rewrite.call(v))
  end
end
# Keep Douyin's existing /ad/ mock instead of rejecting unrelated zlink URLs.
if http.fetch('mitm',[]).include?('zlink.ugsdk.cn') && http.fetch('mock',[]).any?{|m| m['match']=='^https://zlink\.ugsdk\.cn/ad/' && m['status-code']==404}
  rules.delete('DOMAIN,zlink.ugsdk.cn,${args.fanqienovel_ad_policy}')
end
rules.uniq!
raise 'Rule conflict' unless rules.map{|x|x.split(',')[0,2]}.uniq.size==rules.size
http.each_value(&:uniq!)
raise 'Unexpected MitM' if http['mitm'].any?{|x|x.include?('*')}
data={'name'=>'AdBlock','homepage'=>'https://github.com/yzzhaophys/Stash-Override','openUrl'=>'https://github.com/yzzhaophys/Stash-Override/blob/main/Collection/AdBlock.stoverride','desc'=>"#{files.size} 款应用去广告，涉及 #{http['mitm'].size} 个 HTTPS 解密主机。勿与单份重复启用。",'author'=>'yzzhao','category'=>'去广告','arguments-version'=>1,'arguments'=>args,'rules'=>rules,'http'=>http,'script-providers'=>providers}
out="# Original Author: your98k\n# Maintainer: yzzhao\n"+YAML.dump(data,line_width:-1).sub(/\A---\n/,'')
raise 'Unsupported collection arguments-version' unless data['arguments-version']==1
raise 'Serialization' unless YAML.safe_load(out)==data
raise 'Argument reference' unless out.scan(/\$\{args\.(\w+)\}/).flatten.uniq.sort==args.keys.sort
File.write('Collection/AdBlock.stoverride',out)
puts [files.size,rules.size,args.size,providers.size,http.transform_values(&:size)].inspect
