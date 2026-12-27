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
 'ChinaMobile'=>%w[m.sd.10086.cn/zapi/app_common/homeWelcome/welcome.do client.app.coc.10086.cn/biz-orange/DN/dropsAdverService/getDropsAdverNew client.app.coc.10086.cn/biz-orange/DN/init/startInit],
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
  key=(doc==single ? '' : name.downcase+'_')+{'Pinduoduo'=>'gateway_filter','Meituan'=>'shark_filter'}.fetch(name,'amdc_filter')
  token='$'+'{args.'+key+'}'
  group=doc['rules'].select{|r|r.include?(token)}
  raise key unless group.size==count && doc['arguments'][key]['default']=='OR'
  %w[OR AND].each do |op|
   group.each{|r|raise key unless r.sub(token,op).start_with?("AND,((#{op},((NETWORK,TCP),(NETWORK,UDP))),")}
  end
 end
end
puts 'Waves 2 and 3: standalone and combined mock, jq, domain and switch checks passed'
