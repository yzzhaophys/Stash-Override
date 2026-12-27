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
raise unless bd['rules'].size==114 && (shortdrama_rules-bd['rules']).empty? && bd['rules'].grep(/reading-ad/).size==1
raise if all['http']['mitm'].include?('zlink.ugsdk.cn') || all['rules'].any?{|r|r.split(',')[2]=='DIRECT'}
bd['http'].each{|k,v|v.each{|e|raise unless all['http'][k].count(e)==1}}
paths=bd['http']['mock'].map{|m|Regexp.new(m['match'])}
%w[aweme.snssdk.com/api/ad/test api5-normal-lq.amemv.com/api/ad/test api5-normal-m.amemv.com/api/ad/test].each do |p|
  raise unless paths.one?{|r|r.match?("https://#{p}")}
  raise if paths.any?{|r|r.match?("https://#{p.sub('/ad/','/user/')}")}
end
opts=bd.fetch('arguments')
raise unless opts.fetch('shared_filter').fetch('default')=='^'
raise unless bd['rules'].count{|r|r.include?('args.shared_filter')}==3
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
choices.first.product(*choices[1,5]).each do |row|
  params=opts.transform_values{|v|v['default']}.merge(opts.keys.first(6).zip(row).to_h)
  rules=bd['rules'].reject{|r|r.start_with?('AND,')}.map do |r|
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
  %w[mon11-misc-lq.fqnovel.com mssdk.zijieapi.com a.toutiaocloud.com applog.zijieapi.com].each{|h|tests[h]=params['log_filter']=='^' ? params['log_policy'] : nil}
  %w[minigame3-normal.zijieapi.com minigame4-normal-hl.zijieapi.com p3-mgsdk-sign.dailygn.com p6-mgsdk-sign.byteimg.com p3-developer.bytemaimg.com].each{|h|tests[h]=params['game_filter']=='^' ? 'REJECT,pre-matching' : nil}
  %w[byteactivity.com a.byteactivity.com a.b.byteactivity.com sf3-ttcdn-tos.pstatp.com lf-cdn-tos.bytescm.com].each{|h|tests[h]=params['shared_filter']=='^' ? params['ad_policy'] : nil}
  %w[api3-normal.fqnovel.com reading.snssdk.com reading-lq.snssdk.com ichannel.snssdk.com is.snssdk.com is-lq.snssdk.com i.snssdk.com i-lq.snssdk.com security.snssdk.com vas-lf-x.snssdk.com lf3-static.bytednsdoc.com lf3-reading.fqnovelstatic.com zlink.ugsdk.cn otherbyteactivity.com lf1-cdn-tos.bytescm.com sub.sf3-ttcdn-tos.pstatp.com].each{|h|tests[h]=nil}
  %w[hongguoapp.com cdn.hongguosdk.com].each{|h|tests[h]=params['hongguo_extra']=='^' ? params['ad_policy'] : nil}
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

def rendered_rules(doc,params)
  doc['rules'].map{|r|r.gsub(/\$\{args\.(\w+)\}/){params.fetch($1)}}
end
general=load_override('System/General.stoverride')
raise unless (general.keys-%w[name desc author category icon homepage openUrl date version log-level dns script rules]).empty?
raise unless general['log-level']=='error' && general['dns']=={'nameserver'=>%w[https://doh.pub/dns-query https://dns.alidns.com/dns-query]}
raise unless general['script']=={'shortcuts'=>{'quic'=>"network == 'udp' and dst_port == 443"}}
raise unless general['rules']==%w[PROTOCOL,STUN,REJECT,no-track PROTOCOL,QUIC,REJECT,no-track SCRIPT,quic,REJECT,no-track DOMAIN-KEYWORD,stun,REJECT,no-track]
puts 'General: STUN, QUIC and UDP 443 only'
[bd].each do |doc|
  args=doc['arguments']
  defaults=args.transform_values{|o|o['default']}
  raise unless defaults['httpdns_policy']=='REJECT'
  keys=args.keys.drop(6)
  options=keys.map{|k|args[k]['options'].map{|o|o['value']}}
  rows=options.first.product(*options.drop(1))
  rows.each do |values|
    params=defaults.merge(keys.zip(values).to_h)
    rendered=rendered_rules(doc,params)
    rendered.each_with_index do |r,i|
      template=doc['rules'][i]
      if template.include?('args.httpdns_policy')
        raise r unless r.end_with?(','+params['httpdns_policy'])
      end
      if r.start_with?('AND,')
        key=template[/args\.(\w+)/,1]
        expected=params[key]=='OR' ? 'OR' : 'AND'
        raise r unless r.start_with?("AND,((#{expected},((NETWORK,TCP),(NETWORK,UDP))),(")
        raise r unless r.count('(')==r.count(')')
      elsif r.start_with?('DOMAIN-REGEX,')
        Regexp.new(r.split(',')[1])
      end
    end
    raise unless rendered.grep(/NETWORK,TCP/).size==12
    patterns=rendered.grep(/^DOMAIN-REGEX,/).map{|r|Regexp.new(r.split(',')[1])}
    {'polaris2-normal-hl.amemv.com'=>'core_filter','klink5-hj.amemv.com'=>'promo_filter',
     'down-updatekh06.hbttl.cn'=>'promo_filter','quminglemei.com'=>'promo_filter'}.each do |h,key|
      raise h unless patterns.any?{|re|re.match?(h)}==(params[key]=='^')
    end
    %w[api6-normal-m-hj.amemv.com v5-reading-video.qznovelvod.com].each do |h|
      raise h if patterns.any?{|re|re.match?(h)}
    end
  end
  puts "#{doc['name']} #{rows.size} network option combinations passed"
end
