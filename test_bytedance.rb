require 'yaml'
def load_override(path)
  YAML.safe_load(File.read(path))
end
bd=load_override('Override/ByteDance.stoverride')
all=load_override('Collection/AdBlock.stoverride')
raise unless bd['arguments-version']==1 && !bd.key?('script-providers')
raise unless bd['http']==load_override('Override/Douyin.stoverride')['http']
bd['http'].each{|k,v|v.each{|e|raise unless all['http'][k].count(e)==1}}
paths=bd['http']['mock'].map{|m|Regexp.new(m['match'])}
%w[aweme.snssdk.com/api/ad/test zlink.ugsdk.cn/ad/test].each do |p|
  raise unless paths.one?{|r|r.match?("https://#{p}")}
  raise if paths.any?{|r|r.match?("https://#{p.sub('/ad/','/user/')}")}
end
opts=bd.fetch('arguments')
choices=opts.map do |k,v|
  key=(%w[ad_policy block_mgsdk].include?(k) ? 'fanqienovel_' : 'bytedance_')+k
  raise unless all['arguments'].fetch(key).reject{|x,_|x=='title'}==v.reject{|x,_|x=='title'}
  values=v['options'].map{|o|o['value']}
  raise unless values.include?(v['default'])
  values
end
bd['rules'].each do |r|
  q=r.gsub(/args\.(\w+)/){|_| 'args.'+(%w[ad_policy block_mgsdk].include?($1) ? 'fanqienovel_' : 'bytedance_')+$1}
  raise q unless all['rules'].count(q)==1
end
count=0
choices.first.product(*choices.drop(1)).each do |row|
  params=opts.keys.zip(row).to_h
  rules=bd['rules'].map do |r|
    kind,pat,action=r.gsub(/\$\{args\.(\w+)\}/){params.fetch($1)}.split(',',3)
    raise r unless ['DIRECT','REJECT','REJECT,pre-matching','REJECT-DROP'].include?(action)
    [kind,pat,action]
  end
  tests={
    'api6-normal-lq.fqnovel.com'=>'DIRECT',
    'mon11-misc-lq.fqnovel.com'=>params['log_policy'],
    'minigame3-normal.zijieapi.com'=>params['block_mgsdk'],
    'ads5-normal.zijieapi.com'=>params['ad_policy'],
    'hongguo.ad.example.com'=>params['ad_policy'],
    'p3-ad-sign.byteimg.com'=>params['ad_policy'],
    'content-open.douyin.com'=>params['ad_policy']
  }
  %w[hongguoapp.com cdn.hongguosdk.com].each{|h|tests[h]=params['hongguo_extra']=='^' ? params['ad_policy'] : nil}
  %w[otherhongguoapp.com hongguoapp.com.invalid dig.bdurl.net dig.zjurl.cn p6-novel.byteimg.com v5-reading-video.qznovelvod.com].concat(bd['http']['mitm']).each{|h|tests[h]=nil}
  tests.each do |host,expected|
    match=rules.find do |kind,pat,_|
      case kind
      when 'DOMAIN' then host==pat
      when 'DOMAIN-SUFFIX' then host==pat || host.end_with?('.'+pat)
      when 'DOMAIN-WILDCARD' then File.fnmatch?(pat,host)
      when 'DOMAIN-KEYWORD' then host.include?(pat)
      when 'DOMAIN-REGEX' then Regexp.new(pat).match?(host)
      else raise kind
      end
    end
    raise host unless (match && match.last)==expected
  end
  count+=1
end
puts "ByteDance #{count} parameter combinations passed"
