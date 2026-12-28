require 'yaml'
require 'json'
require 'open3'
require 'base64'

def default_http(path)
  doc=YAML.safe_load(File.read(path))
  h=doc['http']
  h.fetch('mock',[]).each do |m|
    m['match']=m['match'].gsub(/\$\{args\.(\w+)\}/){doc.fetch('arguments').fetch($1).fetch('default')}
  end
  h
end

def splash_checks
  bundle=default_http('Collection/AdBlock.stoverride')
  checks=0
  test=lambda do |app,targets|
    local=default_http("Override/#{app}.stoverride")
    targets.each do |target,expected|
      url="https://#{target}"
      [local,bundle].each do |http|
        raise target unless http['mitm'].include?(target.split('/').first)
        hits=http.fetch('mock').select{|m|Regexp.new(m['match']).match?(url)}
        if !expected
          raise target unless hits.empty?
        else
          raise target unless hits.size==1
          hit=hits.first
          case expected
          when :gif
            raise target unless hit['status-code']==200 && Base64.strict_decode64(hit['base64']).start_with?('GIF')
          when :reject
            raise target unless hit['status-code']==404 && hit['base64']==''
          else
            raise target unless hit['status-code']==200 && JSON.parse(hit['text'])==expected
          end
        end
        checks+=1
      end
    end
  end
  %w[xiaohongshu rnote].each do |domain|
    root="edith.#{domain}.com/api/sns/v2/"
    empty={'code'=>0,'success'=>true,'msg'=>'','data'=>[]}
    test.call('RedNote',{
      root+'system_service/splash?foo=1'=>empty,
      root+'system_service/splash_async_optimization'=>empty.merge('msg'=>'成功','data'=>{'ads_id'=>'-1','track_id'=>'','request_id'=>'','track_url'=>''}),
      root+'ads/resource'=>empty.merge('msg'=>'成功'),
      root.sub('edith','www')+'ads/resource?foo=2'=>empty.merge('msg'=>'成功'),
      root+'guide/home_guide'=>nil,root+'system_service/splash_config'=>nil,root+'ads/resource/list'=>nil})
  end
  %w[pinduoduo yangkeduo].each do |domain|
    root="api.#{domain}.com/api/"
    test.call('Pinduoduo',{root+'cappuccino/splash?foo=1'=>{},root+'cappuccino/splash'=>{},root+'cappuccino/splash_detail'=>nil,root+'order/list'=>nil,root+'payment'=>nil})
  end
  %w[app client.app.coc].each do |host|
    root="#{host}.10086.cn/biz-orange/DN/"
    test.call('ChinaMobile',{root+'explorePage/getAdverList?x=1'=>:reject,root+'init/startInit'=>:reject,root+'init/startInitExtra'=>nil,root+'init/getNavigation'=>nil,root+'explorePage/getAdverListMore'=>nil})
  end
  test.call('JD',{'m.360buyimg.com/mobilecms/s1125x2436_jfs/a.jpg'=>:gif,'m.360buyimg.com/mobilecms/s1242x2688_jfs/a.jpg'=>:gif,'m.360buyimg.com/mobilecms/s1080x1920_jfs/a.jpg'=>:gif,'m.360buyimg.com/mobilecms/s1080x1080_jfs/a.jpg'=>nil,'m.360buyimg.com/product/s1080x1920_jfs/a.jpg'=>nil,'storage.360buyimg.com/material-video/video/a.mp4'=>:reject,'storage.360buyimg.com/appcartsoa/client/cart_egg_entry.json'=>nil})
  test.call('Taobao',{'heic.alicdn.com/imgextra/i1/abc-12-tps-1080-2400.jpg_1080x2400q90.jpg_.heic'=>:gif,'heic.alicdn.com/imgextra/i1/abc-1-tps-1080-1080.jpg_1080x1080q90.jpg_.heic'=>nil,'gw.alicdn.com/imgextra/i1/foo_!!1-2-tps-720-1280.jpg_720x1280.webp'=>:gif})
  local=default_http('Override/RedNote.stoverride')
  %w[splash_config config].each do |path|
    rows=local['body-rewrite'].select{|r|r.include?("system_service/#{path}") && r.include?(' response-jq ')}
    raise path unless rows.size==1 && bundle['body-rewrite'].include?(rows.first)
    pattern,filter=rows.first.split(' response-jq ',2)
    %w[edith www rec].each do |sub|
      match=Regexp.new(pattern).match?("https://#{sub}.rnote.com/api/sns/v1/system_service/#{path}?a=1")
      raise path unless match==(sub=='edith'||path=='splash_config')
    end
    data={'theme'=>1,'ads_groups'=>[1],'splash_groups'=>[2],'bidding_ads'=>[3],'per_day_max_show'=>5,'splash'=>{'ads'=>[1]}}
    clean=path=='config' ? data.reject{|k,_|k=='splash'} : data.merge('ads_groups'=>[],'splash_groups'=>[],'bidding_ads'=>[],'per_day_max_show'=>0)
    inputs=[{'data'=>data},{'data'=>nil},false,[],{'data'=>{'theme'=>1}}]
    result,err,status=Open3.capture3('jq','-c',filter,stdin_data:inputs.map(&:to_json).join("\n"))
    raise err unless status.success?
    raise path unless result.lines.map{|l|JSON.parse(l)}==[{'data'=>clean}]+inputs.drop(1)
  end
  puts "#{checks} splash mock checks and RedNote jq checks passed"
end
splash_checks

# Verify both the standalones and the collection, including shared API exclusions.
def second_round_checks
  bundle=default_http('Collection/AdBlock.stoverride')
  count=0
  check=lambda do |name,cases|
    standalone=default_http("Override/#{name}.stoverride")
    cases.each do |target,expected|
      %w[http https].each do |scheme|
        url="#{scheme}://#{target}"
        expected_for_url = (scheme=="http" && name=="DiDi") ? nil : expected
        [standalone,bundle].each do |http|
          hits=http.fetch('mock',[]).select{|row| Regexp.new(row.fetch('match')).match?(url)}
          raise url unless hits.size==(expected_for_url.nil? ? 0 : 1)
          if expected_for_url
            raise url unless http['mitm'].include?(target.split('/').first)
            hit=hits.first
            if expected==:gif
              raise url unless Base64.strict_decode64(hit['base64']).start_with?('GIF')
            elsif expected==:reject
              raise url unless hit['status-code']==404
            else
              raise url unless hit['status-code']==200 && JSON.parse(hit['text'])==expected
            end
          end
          count+=1
        end
      end
    end
  end
  check.call('JD',{
    'm.360buyimg.com/mobilecms/s1080x1920_jfs/test.jpg'=>:gif,
    'storage.360buyimg.com/material-video/video/a.mp4'=>:reject,
    'storage.360buyimg.com/material-video/video_detail/a.mp4'=>nil,
    'api.m.jd.com/client.action?'=>nil,'api.m.jd.com/client.action?functionId=login'=>nil,
    'm.360buyimg.com/mobilecms/s800x800_jfs/a.jpg'=>nil})
  root='interface.music.163.com/'
  empty={'code'=>200,'ads'=>{}}
  check.call('NetEaseMusic',{
    root+'api/ad/get'=>empty,root+'api/ad/get/?x=1'=>empty,
    root+'api/ad/get?x=1'=>empty,root+'api/ad/getExtra'=>{},
    root+'api/ad'=>{},root+'api/ad/other'=>{},root+'eapi/ad/get'=>{},
    root+'weapi/song/detail'=>nil,root+'api/advert'=>nil,root+'eapi/delivery/deliver'=>{},
    'interface3.music.163.com/eapi/ad/listening/rights'=>{}})
  check.call('Umetrip',{'oss.umetrip.com/fs/advert/polite?x=1'=>{},
    'oss.umetrip.com/fs/advert/politeExtra'=>nil,
    'startup.umetrip.com/gateway/api/umetrip/native'=>:reject,
    'discardrp.umetrip.com/gateway/api/umetrip/native'=>:reject})
  check.call('DiDi',%w[getMulti xpget getInsActivityV2 getPreload].map{|p|
    ["res.xiaojukeji.com/resapi/activity/#{p}?x=1",{}]}.to_h)
  puts "#{count} second-round mock and exclusion checks passed"
end
second_round_checks
