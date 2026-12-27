require_relative 'app_filters'
require_relative 'network_rules'
require 'yaml'
require 'json'
Dir.chdir(__dir__)
args,providers,http,rules = {},{},{},[]
files=Dir['Override/*.stoverride'].sort - %w[Override/Douyin.stoverride Override/FanqieNovel.stoverride]
abort 'Missing ByteDance' unless files.include?('Override/ByteDance.stoverride')
abort 'Empty Override directory' if files.empty?
# Validate every routing action, including non-default select options.
def check_filter_rules(app)
  approved=approved_filters(app)+approved_network(app)
  app.fetch('rules',[]).each do |rule|
    next if approved.include?(rule)
    if rule.start_with?('AND,')
      prefix={'ByteDance'=>'','AdBlock'=>'bytedance_'}.fetch(app['name'])
      original=rule.gsub('args.'+prefix,'args.')
      raise rule unless shortdrama_rules.include?(original)
      rule.scan(/\$\{args\.(\w+)\}/).flatten.each do |id|
        opt=app.fetch('arguments').fetch(id)
        allow=id.end_with?('policy') ? %w[REJECT REJECT-DROP] : %w[OR AND]
        raise id unless opt['options'].map{|o|o['value']}==allow && opt['default']==allow.first
      end
      next
    end
    kind,host,action=rule.split(',',3)
    valid_kind=%w[DOMAIN DOMAIN-SUFFIX DOMAIN-WILDCARD DOMAIN-KEYWORD DOMAIN-REGEX].include?(kind)
    raise "#{app['name']} unsupported filter: #{rule}" unless valid_kind && !host.to_s.empty? && action
    actions=[action]
    rule.scan(/\$\{args\.(\w+)\}/).flatten.uniq.each do |key|
      opt=app.fetch('arguments').fetch(key)
      values=opt.fetch('options').map{|o|o.fetch('value')}
      raise "Invalid filter option #{key}" unless values.include?(opt['default']) && values.all?{|v|String===v && !v.match?(/[\r\n]/)}
      token='$'+'{args.'+key+'}'
      if host.include?(token)
        raise "Invalid domain option #{key}" if values.any?{|v|v.include?(',')}
      end
      actions=actions.product(values).map{|a,v|a.gsub(token){v}} if action.include?(token)
    end
    raise "#{app['name']} routing action in #{rule}" unless actions.all?{|a|a.match?(/\AREJECT(?:-DROP)?(?:,pre-matching)?\z/)}
  end
end
files.each do |path|
  a=YAML.safe_load(File.read(path))
  name=File.basename(path,'.stoverride')
  raise name unless name==a['name'] && name.match?(/\A[a-zA-Z0-9]+\z/)
  unknown=a.keys-%w[name desc author icon homepage openUrl category date version arguments arguments-version rules http script-providers]
  raise unknown.inspect unless unknown.empty?
  raise "#{name} unsupported arguments-version" if (a.key?('arguments') || a.key?('arguments-version')) && a['arguments-version'] != 1
  # Only reviewed upstream network filters may cross the application boundary.
  network_fields=a.select{|key,_| %w[arguments rules http script-providers].include?(key)}
  network_fields=network_fields.merge("rules"=>a["rules"]-shortdrama_rules).reject{|k,_|k=="arguments"} if name=="ByteDance"
  if APP_DNS.key?(name)
    network_fields['rules']=a['rules']-approved_filters(a)
    network_fields['arguments']=a['arguments'].reject{|k,_|k=='httpdns_policy'}
  end
  plain=network_fields.to_s.delete('\\').downcase
  raise "#{name}: unreviewed HTTPDNS filter" if plain.match?(/httpdns|dig\.bdurl\.net|dig\.zjurl\.cn|dns\.jd\.com/)
  check_filter_rules(a)
  rename={}
  a.fetch('arguments',{}).each do |k,v|
    id=name.downcase+'_'+k
    # Retain saved collection choices across the consolidation.
    id='fanqienovel_'+k if name=='ByteDance' && k=='ad_policy'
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
    if k=='force-http-engine'
      raise k unless %w[Amap Goofish Taobao].include?(name) && v==['amdc.m.taobao.com:80']
    else
      raise k unless %w[mitm script mock body-rewrite].include?(k) && Array===v
    end
    (http[k]||=[]).concat(rewrite.call(v))
  end
end
raise 'zlink belongs to the main configuration' if rules.any?{|r|r.split(',')[1]=='zlink.ugsdk.cn'}
rules.uniq!
raise 'Rule conflict' unless rules.map{|x|x.start_with?('AND,') ? x.rpartition(',').first : x.split(',')[0,2]}.uniq.size==rules.size
http.each_value(&:uniq!)
raise 'Unexpected MitM' if http['mitm'].any?{|x|x.include?('*')}
data={'name'=>'AdBlock','homepage'=>'https://github.com/yzzhaophys/Stash-Override','openUrl'=>'https://github.com/yzzhaophys/Stash-Override/blob/main/Collection/AdBlock.stoverride','desc'=>"#{files.size} 份去广告复写，涉及 #{http['mitm'].size} 个 HTTPS 解密主机。勿与单份重复启用。",'author'=>'yzzhao','category'=>'去广告','arguments-version'=>1,'arguments'=>args,'rules'=>rules,'http'=>http,'script-providers'=>providers}
check_filter_rules(data)
out="# Original Author: your98k\n# nethao/openwrt-shortdrama-adblock (MIT, see upstream/nethao/LICENSE)\n# Maintainer: yzzhao\n"+YAML.dump(data,line_width:-1).sub(/\A---\n/,'')
raise 'Unsupported collection arguments-version' unless data['arguments-version']==1
raise 'Serialization' unless YAML.safe_load(out)==data
raise 'Argument reference' unless out.scan(/\$\{args\.(\w+)\}/).flatten.uniq.sort==args.keys.sort
File.write('Collection/AdBlock.stoverride',out)
puts [files.size,rules.size,args.size,providers.size,http.transform_values(&:size)].inspect
require_relative 'test_bytedance'
require_relative 'test_app_filters'
require_relative 'test_splash'
require_relative 'test_wave1'
require_relative 'test_wave23'
