require_relative 'test_splash'
bundle=default_http('Collection/AdBlock.stoverride')
cases={
 'Taobao'=>%w[guide-acs.m.taobao.com/gw/mtop.taobao.wireless.home.splash.awesome.get/1.0/?a=1 guide-acs.m.taobao.com/gw/mtop.taobao.wireless.home.get/1.0/],
 'Goofish'=>%w[g-acs.m.goofish.com/gw/mtop.idle.splash.ads/2.0/ acs.m.goofish.com/gw/mtop.idle.splash.ads_info],
 'Pinduoduo'=>%w[api.yangkeduo.com/api/cappuccino/splash?x=1 api.yangkeduo.com/api/cappuccino/splash_detail],
 'Meituan'=>%w[mop.meituan.com/api/v3/openscreen?ad=1 img.meituan.net/bizad/abc.jpg mop.meituan.com/api/v3/appstatus?address=x],
 'Bilibili'=>%w[manga.bilibili.com/twirp/comic.v1.Comic/ListFlash manga.bilibili.com/twirp/comic.v1.Comic/FlashCard],
 'Weibo'=>%w[sdkapp.uve.weibo.com/interface/sdk/sdkconfig.php sdkapp.uve.weibo.com/interface/sdk/user.php],
 'Zhihu'=>%w[api.zhihu.com/commercial_api/ads api.zhihu.com/answers/123],
 'ChinaMobile'=>%w[m.sd.10086.cn/zapi/app_common/homeWelcome/welcome.do client.app.coc.10086.cn/biz-orange/DN/dropsAdverService/getDropsAdverNew client.app.coc.10086.cn/biz-orange/DN/init/startInit?x=1 client.app.coc.10086.cn/biz-orange/DN/homepagePopup/getSortInfo client.app.coc.10086.cn/biz-orange/DN/init/startInitExtra],
 'Ctrip'=>%w[m.ctrip.com/restapi/soa2/111/scjson/tripAds m.ctrip.com/restapi/soa2/111/scjson/tripAdsOrder],
 'Fenbi'=>%w[keapi.fenbi.com/activity/app/launcher hera-webapp.fenbi.com/activity/app/launcher hera-webapp.fenbi.com/activity/app/launcher_info]
}
cases.each do |name,urls|
 [default_http("Override/#{name}.stoverride"),bundle].each do |h|
  urls.each do |url|
   raise url unless h['mitm'].include?(url.split('/').first)
   schemes=name=='Zhihu' ? ['https'] : %w[https http]
   schemes.each do |scheme|
    hits=h['mock'].count{|m|Regexp.new(m['match']).match?("#{scheme}://#{url}")}
    raise url unless hits==(url==urls.last ? 0 : 1)
   end
  end
 end
end
[default_http('Override/RedNote.stoverride'),bundle].each do |h|
 jq=h['body-rewrite'].find{|r|r.include?('system_service/config')}.split(' response-jq ').last
 result,status=Open3.capture2('jq',jq,stdin_data:'{"data":{"loading_img":"x","splash":true,"store":1}}')
 raise 'RedNote' unless status.success? && JSON.parse(result)=={'data'=>{'store'=>1}}
end
{'Taobao'=>1,'Goofish'=>1,'Pinduoduo'=>6,'Meituan'=>6,'MeetYou'=>1,'QQMusic'=>2}.each do |name,count|
 single=YAML.safe_load(File.read("Override/#{name}.stoverride"))
 [single,YAML.safe_load(File.read('Collection/AdBlock.stoverride'))].each do |doc|
  if %w[MeetYou QQMusic].include?(name)
   hosts=name=='MeetYou' ? %w[axxd.xmseeyouyima.com] : %w[mc.tencentmusic.com monitor.music.qq.com]
   hosts.each{|host|raise host unless doc['rules'].count{|r|r.start_with?("DOMAIN,#{host},")}==1}
   next
  end
  group=case name
  when 'Taobao','Goofish'
    ua=name=='Taobao' ? '%E6%B7%98%E5%AE%9D' : '%E9%97%B2%E9%B1%BC'
    doc['rules'].select{|r|r.include?("USER-AGENT,#{ua}") && r.include?('/amdc/mobileDispatch')}
  when 'Meituan' then doc['rules'].grep(/^DOMAIN,shark[.-].*,REJECT$/)
  when 'Pinduoduo' then doc['rules'].grep(/^DOMAIN,(ta|th|titan)[^,]*\.pinduoduo\.com,.*domain_policy\},pre-matching$/)
  end
  raise name unless group.size==count
 end
end
puts 'Waves 2 and 3: mocks, jq and dedicated filters passed'
%w[Damai ChinaMobile].each do |name|
 [default_http("Override/#{name}.stoverride"),bundle].each do |h|
  targets={}
  if name=='Damai'
   root='acs.m.taobao.com/gw/mtop.damai.'
   %w[wireless.home.welcome mec.popup.get].each do |api|
    ['', '?a=1', '/1.0/', '/2.0/json?a=1', '/extra'].each{|suffix|targets[root+api+suffix]=200}
    targets[root+api+'Extra/1.0/']=nil
   end
   targets[root+'order.detail/1.0/']=nil
  else
   root='client.app.coc.10086.cn/biz-orange/DN/'
   targets[root+'homepagePopup/getSortInfo?x=1']=200
   targets[root+'dropsAdverService/getDropsAdverNew']=200
   targets[root+'init/startInit/?a=1']=404
   targets[root+'homepagePopup/getSortInfoMore']=nil
   targets[root+'uamonekeylogin/autoLogin']=nil
   targets['app.10086.cn/biz-orange/DN/homepagePopup/getSortInfo']=nil
   url='https://'+root+'multipleInterfaces/aggregationData'
   rows=h['body-rewrite'].map{|row|row.split(' response-jq ',2)}.select{|p,_|Regexp.new(p).match?(url+'?a=1')}
   raise url unless rows.size==1 && !Regexp.new(rows.first.first).match?(url+'Extra')
   clean={'rspBody'=>{'popUpList'=>[{'isAdvert'=>0},nil,{'notice'=>1}],'balance'=>3},'status'=>0}
   src=JSON.parse(clean.to_json)
   src['rspBody'].merge!('topPullSecond'=>1,'notSufficientFundsAdver'=>{},'suspensionAdver'=>1)
   src['rspBody']['popUpList'] += [{'isAdvert'=>'1'},{'isAdvert'=>1}]
   same=[clean,{},nil,[],{'rspBody'=>'opaque'},{'rspBody'=>{'popUpList'=>false}}]
   out,err,status=Open3.capture3('jq','-c',rows.first.last,stdin_data:([src]+same).map(&:to_json).join("\n"))
   raise err unless status.success? && out.lines.map{|l|JSON.parse(l)}==[clean]+same
  end
  targets.each do |path,code|
   %w[http https].each do |scheme|
    hits=h['mock'].select{|m|Regexp.new(m['match']).match?(scheme+'://'+path)}
    raise path unless hits.map{|m|m['status-code']}==Array(code)
    raise path if code==200 && JSON.parse(hits.first['text'])!={}
    raise path if code==404 && hits.first['base64']!=''
   end
  end
 end
end
puts 'Damai and ChinaMobile: splash status, payload, exclusions and aggregation checks passed'

# Damai's upstream AMDC filter is limited to its exact appkey and cleartext endpoint.
damai=YAML.safe_load(File.read('Override/Damai.stoverride'))
damai_bundle=YAML.safe_load(File.read('Collection/AdBlock.stoverride'))
expected='AND,((URL-REGEX,^http://amdc\\.m\\.taobao\\.com(?::80)?/amdc/mobileDispatch\\?(?:[^#?&]+&)*appkey=23782110(?:&|$))),REJECT,no-track'
[damai,damai_bundle].each do |doc|
 raise 'Damai AMDC rule missing or duplicated' unless doc['rules'].count(expected)==1
 raise 'Damai AMDC engine scope' unless doc['http']['force-http-engine']==['amdc.m.taobao.com:80']
 pattern=Regexp.new(expected.split('URL-REGEX,',2)[1].split(')),REJECT',2)[0])
 %w[
  http://amdc.m.taobao.com/amdc/mobileDispatch?appkey=23782110
  http://amdc.m.taobao.com:80/amdc/mobileDispatch?foo=1&appkey=23782110&v=2
 ].each{|url|raise url unless pattern.match?(url)}
 %w[
  http://amdc.m.taobao.com/amdc/mobileDispatch?appkey=23782111
  http://amdc.m.taobao.com/amdc/mobileDispatch?foo=1
  http://amdc.m.taobao.com/amdc/mobileDispatchExtra?appkey=23782110
  http://amdc.m.taobao.com:81/amdc/mobileDispatch?appkey=23782110
  https://amdc.m.taobao.com/amdc/mobileDispatch?appkey=23782110
 ].each{|url|raise url if pattern.match?(url)}
end
puts 'Damai: exact cleartext AMDC appkey and port scope passed'

# Amap's exact startup-init API uses the upstream reject-dict behavior.
[default_http('Override/Amap.stoverride'),bundle].each do |h|
  url='https://m5.amap.com/ws/shield/dsp/app/startup/init?app=ios&v=1'
  hits=h.fetch('mock').select{|row|Regexp.new(row.fetch('match')).match?(url)}
  raise 'Amap startup init mock' unless hits.size==1 && hits.first['status-code']==200 && JSON.parse(hits.first['text'])=={}
  raise 'Amap startup init MitM' unless h.fetch('mitm').include?('m5.amap.com')
  %w[
    https://m5.amap.com/ws/shield/dsp/app/startup/init
    https://m5.amap.com/ws/shield/dsp/app/startup/initExtra?app=ios
  ].each{|candidate|raise candidate unless h['mock'].none?{|row|Regexp.new(row.fetch('match')).match?(candidate)}}
end

# Damai's existing page switch now covers its banner, upsell list, and feed card.
damai_docs=[YAML.safe_load(File.read('Override/Damai.stoverride')),YAML.safe_load(File.read('Collection/AdBlock.stoverride'))]
damai_docs.each do |doc|
  arg=doc['name']=='Damai' ? 'filter_mine_banner' : 'damai_filter_mine_banner'
  body_rows=doc.fetch('http').fetch('body-rewrite')
  user_row=body_rows.select{|row|row.include?('user') && row.include?('content')}
  feed_row=body_rows.select{|row|row.include?('mypage')}
  raise 'Damai user page rewrite count' unless user_row.size==1 && feed_row.size==1
  {
    user_row.first => [
      ['acs.m.taobao.com/gw/mtop.damai.wireless.user.my.content.get/1.0/?x=1', 'acs.m.taobao.com/gw/mtop.damai.wireless.user.my.content.getExtra/1.0/?x=1'],
      {'data'=>{'banner'=>{'id'=>'banner'},'performFilmVip'=>{'userProfitList'=>[1,2],'keep'=>'member'},'keep'=>'value'}},
      {'data'=>{'performFilmVip'=>{'keep'=>'member'},'keep'=>'value'}}
    ],
    feed_row.first => [
      ['acs.m.taobao.com/gw/mtop.damai.wireless.mypage.feed/1.0/?x=1', 'acs.m.taobao.com/gw/mtop.damai.wireless.mypage.feedExtra/1.0/?x=1'],
      {'data'=>{'feedCard'=>[{'id'=>'promotion'}],'keep'=>'value'}},
      {'data'=>{'keep'=>'value'}}
    ]
  }.each do |row,(paths,source,filtered)|
    expression=row.split(' response-jq ',2).last
    token='$'+'{args.'+arg+'}'
    enabled=expression.gsub(token,'true')
    disabled=expression.gsub(token,'false')
    url='https://'+paths.first
    pattern=row.split(' response-jq ',2).first
    raise url unless Regexp.new(pattern).match?(url)
    raise paths.last if Regexp.new(pattern).match?('https://'+paths.last)
    opaque={'data'=>'opaque'}
    [enabled,disabled].each do |filter|
      output,err,status=Open3.capture3('jq','-c',filter,stdin_data:[source,opaque].map(&:to_json).join("\n"))
      raise err unless status.success?
      got=output.lines.map{|line|JSON.parse(line)}
      expected=filter==enabled ? [filtered,opaque] : [source,opaque]
      raise 'Damai response filter result' unless got==expected
    end
  end
end
puts 'Amap startup init and Damai user-page rewrites passed'

# The www banner mock must leave neighboring APIs and other hosts untouched.
[default_http('Override/Zhihu.stoverride'), bundle].each do |http|
  matching = lambda do |url|
    http.fetch('mock').select { |row| Regexp.new(row.fetch('match')).match?(url) }
  end
  url = 'https://www.zhihu.com/commercial_api/banners_v3/mobile_banner'
  [url, url + '/?foo=bar'].each do |candidate|
    hits = matching.call(candidate)
    raise candidate unless hits.size == 1 && hits.first.values_at('status-code', 'base64') == [200, '']
  end
  [url + '_extra', url + '/details', url.sub('www.', 'm.')].each do |candidate|
    raise candidate unless matching.call(candidate).empty?
  end
  raise 'Zhihu www banner MitM missing' unless http.fetch('mitm').include?('www.zhihu.com')
end
puts 'Zhihu mobile banner mock scope passed'

damai_ip_rule = 'AND,((NOT,((DOMAIN-REGEX,.))),(NETWORK,TCP),(IP-CIDR6,2408:4001:f10::329/128,no-resolve),(DST-PORT,443)),REJECT'
[damai, damai_bundle].each do |document|
  raise 'Damai IPv6 TCP 443 filter missing or duplicated' unless document.fetch('rules').count(damai_ip_rule) == 1
end
puts 'Damai exact unnamed IPv6 TCP 443 filter passed'
