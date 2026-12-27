# Reviewed subset of your98k/Rule-Hub Stash @ 614af83e96a90a0cc722880ef4d6272475b42e64.
# Keep gates local to each override. A network cannot be both TCP and UDP.
APP_DNS = {
  'JD' => %w[dns.jd.com httpdns.jdcloud.com],
  'Meituan' => %w[httpdnsmultiapi.meituan.com httpdnsmultiapivip.meituan.com httpdns.meituan.com httpdnsvip.meituan.com dnspod.meituan.httpdns.qcloud.com dnspod.meituan.httpdns.start.qcloud.com],
  'RedNote' => %w[httpdns.xiaohongshu.com httpdns.rnote.com]
}.freeze
APP_QUIC = {
  'Amap' => %w[amap.com],
  'Bilibili' => %w[bilibili.com biliapi.net biliapi.com biligame.com bilivideo.com bilivideo.cn hdslb.com b23.tv],
  'JD' => %w[jd.com jddj.com 360buyimg.com 360buy.com 3.cn jdcloud.com],
  'RedNote' => %w[xiaohongshu.com rnote.com xhscdn.com],
  'Weibo' => %w[api.weibo.cn api.weibo.com mapi.weibo.cn mapi.weibo.com uve.weibo.com],
  'Meituan' => []
}.freeze
DNS_CHOICES = {
  'OR,((NETWORK,TCP),(NETWORK,UDP)))),REJECT' => 'REJECT（默认）',
  'OR,((NETWORK,TCP),(NETWORK,UDP)))),REJECT-DROP' => 'REJECT-DROP',
  'AND,((NETWORK,TCP),(NETWORK,UDP)))),REJECT' => '跟随通用配置'
}.freeze
def app_filters(name)
  out=APP_DNS.fetch(name,[]).map{|host|'AND,((DOMAIN,'+host+'),(${args.httpdns_policy}'}
  gate='(${args.quic_filter},((NETWORK,TCP),(NETWORK,UDP)))'
  APP_QUIC.fetch(name,[]).each do |host|
    conditions=['PROTOCOL,QUIC']
    udp='AND,((NETWORK,UDP),(DST-PORT,443))'
    conditions << udp if name=='Amap'
    conditions=["OR,((PROTOCOL,QUIC),(#{udp}))"] if %w[JD RedNote].include?(name)
    conditions.each{|test|out << "AND,(#{gate},(DOMAIN-SUFFIX,#{host}),(#{test})),REJECT"}
  end
  out << "AND,(#{gate},(DOMAIN-WILDCARD,mquic-*.meituan.com)),REJECT" if name=='Meituan'
  out.map!{|r|r.sub(/,REJECT$/,',REJECT-NO-DROP,no-track')} if name=='JD'
  out
end
def approved_filters(app)
  name=app['name']
  names=name=='AdBlock' ? APP_QUIC.keys : [name]
  names.flat_map do |n|
    prefix=name=='AdBlock' ? n.downcase+'_' : ''
    expected=app_filters(n).map{|r|r.gsub('args.',"args.#{prefix}")}
    raise "Missing filters for #{n}" unless (expected-app.fetch('rules',[])).empty?
    next [] if expected.empty?
    choices={'quic_filter'=>%w[OR AND]}
    choices['httpdns_policy']=dns_choices(n) if APP_DNS.key?(n)
    choices.each do |k,values|
      opt=app.fetch('arguments').fetch(prefix+k)
      raise k unless opt['type']=='select' && opt['default']==values.first && opt['options'].map{|o|o['value']}==values
    end
    expected
  end
end

# Preserve prior JD choices when users update an installed copy.
JD_DNS_DEFAULT='OR,((NETWORK,TCP),(NETWORK,UDP)))),REJECT-NO-DROP,pre-matching'
def dns_choices(name)
  name=='JD' ? [JD_DNS_DEFAULT]+DNS_CHOICES.keys : DNS_CHOICES.keys
end

require 'json'
REVIEWED_NETWORK=JSON.parse(File.read(File.join(__dir__,'reviewed_network.json'))).freeze
def approved_network(app)
  bundle=app['name']=='AdBlock'
  REVIEWED_NETWORK.flat_map do |name,templates|
    next [] unless bundle || name==app['name']
    prefix=bundle ? name.downcase+'_' : ''
    templates.map do |raw|
      rule=raw.gsub('args.',"args.#{prefix}")
      raise rule unless app.fetch('rules').count(rule)==1
      rule.scan(/\$\{args\.(\w+)\}/).flatten.each do |id|
        opt=app.fetch('arguments').fetch(id)
        values=id.end_with?('domain_policy') ? %w[REJECT-DROP REJECT] : %w[OR AND]
        raise id unless opt['type']=='select' && opt['default']==values.first && opt['options'].map{|o|o['value']}==values
      end
      rule
    end
  end
end
