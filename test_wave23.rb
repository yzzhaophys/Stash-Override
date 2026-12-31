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

puts 'Amap startup init rewrite passed'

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
