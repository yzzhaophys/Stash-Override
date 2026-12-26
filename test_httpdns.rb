require 'json'
require 'yaml'
hosts=JSON.parse(File.read('httpdns_hosts.json'))
collection=YAML.safe_load(File.read('Collection/AdBlock.stoverride'))
def check_switch(app,key,domains)
  opt=app.fetch('arguments').fetch(key)
  raise key unless opt['default']=='a^' && opt['options'].map{|o|o['value']}.sort==['^','a^']
  token='$'+'{args.'+key+'}'
  rules=app.fetch('rules').select{|r|r.include?(token)}
  expected=domains.map{|d|'DOMAIN-REGEX,'+token+Regexp.escape(d)+'$,REJECT,pre-matching'}
  raise key unless expected.sort==rules.sort
  raise key if Array(app.dig('http','mitm')).any?{|h|domains.include?(h)}
end
hosts.each do |name,domains|
  check_switch(YAML.safe_load(File.read("Override/#{name}.stoverride")),'httpdns_filter',domains)
  check_switch(collection,name.downcase+'_httpdns_filter',domains)
end
targets=hosts.values.flatten
probes=targets.flat_map{|d|[d,"sub.#{d}","#{d}.invalid",d.tr('.','x')]}+%w[api.m.jd.com www.meituan.com www.xiaohongshu.com httpdns.qcloud.com]
16.times do |mask|
  rx=[]
  enabled=[]
  hosts.keys.each_with_index do |name,i|
    active=mask[i]==1
    enabled.concat(hosts[name]) if active
    token='$'+'{args.'+name.downcase+'_httpdns_filter}'
    collection['rules'].grep(Regexp.new(Regexp.escape(token))).each do |r|
      rx << Regexp.new(r.split(',')[1].sub(token,active ? '^' : 'a^'))
    end
  end
  probes.each{|d|raise "#{mask} #{d}" unless rx.count{|x|x.match?(d)}==(enabled.include?(d) ? 1 : 0)}
end
puts 'HTTPDNS: 16 independent switch combinations passed'
