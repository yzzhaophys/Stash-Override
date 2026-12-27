require_relative 'network_rules'
require 'yaml'
def load_override(path)
  YAML.safe_load(File.read(path))
end
bd=load_override('Override/ByteDance.stoverride')
all=load_override('Collection/AdBlock.stoverride')
raise unless bd['arguments-version']==1 && !bd.key?('script-providers')
raise unless bd['http'].keys.sort==%w[mitm mock] && bd['http']['mock'].size==1
raise unless bd['http']['mitm'].sort==%w[api5-normal-lq.amemv.com api5-normal-m.amemv.com aweme.snssdk.com]
raise unless bd['rules'].size==113 && (shortdrama_rules-bd['rules']).empty? && bd['rules'].grep(/reading-ad/).size==1
raise if all['http']['mitm'].include?('zlink.ugsdk.cn') || all['rules'].any?{|r|r.split(',')[2]=='DIRECT'}
bd['http'].each{|k,v|v.each{|e|raise unless all['http'][k].count(e)==1}}
paths=bd['http']['mock'].map{|m|Regexp.new(m['match'])}
%w[aweme.snssdk.com/api/ad/test api5-normal-lq.amemv.com/api/ad/test api5-normal-m.amemv.com/api/ad/test].each do |p|
  raise unless paths.one?{|r|r.match?("https://#{p}")}
  raise if paths.any?{|r|r.match?("https://#{p.sub('/ad/','/user/')}")}
end
opts=bd.fetch('arguments')
raise unless opts.keys==%w[ad_policy game_filter]
raise unless opts['game_filter']['default']=='^'
choices=opts.map do |k,v|
  key=(%w[ad_policy].include?(k) ? 'fanqienovel_' : 'bytedance_')+k
  raise unless all['arguments'].fetch(key).reject{|x,_|x=='title'}==v.reject{|x,_|x=='title'}
  values=v['options'].map{|o|o['value']}
  raise unless values.include?(v['default'])
  values
end
bd['rules'].each do |r|
  q=r.gsub(/args\.(\w+)/){|_| 'args.'+(%w[ad_policy].include?($1) ? 'fanqienovel_' : 'bytedance_')+$1}
  raise q unless all['rules'].count(q)==1
end
count=0
choices.first.product(*choices.drop(1)).each do |row|
  params=opts.transform_values{|v|v['default']}.merge(opts.keys.zip(row).to_h)
  rules=bd['rules'].reject{|r|r.match?(/^(AND|IP-CIDR|DST-PORT),/)}.map do |r|
    kind,pat,action=r.gsub(/\$\{args\.(\w+)\}/){params.fetch($1)}.split(',',3)
    raise r unless ['REJECT','REJECT,pre-matching','REJECT-DROP'].include?(action)
    [kind,pat,action]
  end
  tests={
    'api6-normal-lq.fqnovel.com'=>nil,
    'v5-ex-novelapp.fqnovelvod.com'=>params['ad_policy'],
    'v5-se-ex-mc-novelapp.fqnovelvod.com'=>params['ad_policy'],
    'v5-se-daily-reading-ad.qznovelvod.com'=>params['ad_policy'],


    'ads5-normal.zijieapi.com'=>params['ad_policy'],
    'hongguo.ad.example.com'=>params['ad_policy'],
    'p3-ad-sign.byteimg.com'=>params['ad_policy'],
    'content-open.douyin.com'=>params['ad_policy']
  }
  %w[mon11-misc-lq.fqnovel.com mssdk.zijieapi.com a.toutiaocloud.com applog.zijieapi.com].each{|h|tests[h]='REJECT,pre-matching'}
  %w[minigame3-normal.zijieapi.com minigame4-normal-hl.zijieapi.com p3-mgsdk-sign.dailygn.com p6-mgsdk-sign.byteimg.com p3-developer.bytemaimg.com].each{|h|tests[h]=params['game_filter']=='^' ? 'REJECT,pre-matching' : nil}
  %w[byteactivity.com a.byteactivity.com a.b.byteactivity.com sf3-ttcdn-tos.pstatp.com lf-cdn-tos.bytescm.com].each{|h|tests[h]=params['ad_policy']}
  %w[api3-normal.fqnovel.com reading.snssdk.com reading-lq.snssdk.com ichannel.snssdk.com is.snssdk.com is-lq.snssdk.com i.snssdk.com i-lq.snssdk.com security.snssdk.com vas-lf-x.snssdk.com lf3-static.bytednsdoc.com lf3-reading.fqnovelstatic.com zlink.ugsdk.cn otherbyteactivity.com lf1-cdn-tos.bytescm.com sub.sf3-ttcdn-tos.pstatp.com].each{|h|tests[h]=nil}
  %w[hongguoapp.com cdn.hongguosdk.com].each{|h|tests[h]=nil}
  %w[v5-ex-reading-video.fqnovelvod.com v5-se-ex-mc-reading-video.fqnovelvod.com v3-ex-novelapp.fqnovelvod.com cdn.v5-ex-novelapp.fqnovelvod.com v5-ex-novelapp.fqnovelvod.com.invalid otherhongguoapp.com hongguoapp.com.invalid p6-novel.byteimg.com v5-reading-video.qznovelvod.com].concat(bd['http']['mitm']).each{|h|tests[h]=nil}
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

general=load_override('System/General.stoverride')
raise unless (general.keys-%w[name desc author category icon homepage openUrl date version log-level dns rules]).empty?
raise unless general['log-level']=='error' && general['dns']=={'nameserver'=>%w[https://doh.pub/dns-query https://dns.alidns.com/dns-query]}
raise unless general['rules']==%w[PROTOCOL,STUN,REJECT,no-track PROTOCOL,QUIC,REJECT,no-track AND,((NETWORK,UDP),(DST-PORT,443)),REJECT,no-track]
puts 'General: STUN, QUIC and UDP 443 only'
