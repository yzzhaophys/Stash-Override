require 'ipaddr'
require 'json'
require 'yaml'
require 'open3'
require_relative 'app_filters'

def wave_render(pattern,opts)
  pattern.gsub(/\$\{args\.(\w+)\}/){opts.fetch($1).to_s}
end

def wave_checks
  all=YAML.safe_load(File.read('Collection/AdBlock.stoverride'))
  apps=%w[JD Amap DiDi NetEaseMusic Umetrip].map{|n|[n,YAML.safe_load(File.read("Override/#{n}.stoverride"))]}.to_h
  domain_count=0
  cases=0
  apps.each do |name,app|
    prefix=name.downcase+'_'
    args=app.fetch('arguments',{})
    raise name unless app['version'].start_with?('2.')
    args.each do |id,opt|
      renamed=all['arguments'].fetch(prefix+id)
      raise id unless renamed.merge('title'=>opt['title'])==opt
    end
    h=app['http']
    h.each do |field,items|
      items.each do |item|
        expected=JSON.parse(JSON.generate(item).gsub('args.',"args.#{prefix}"))
        raise field unless all['http'].fetch(field).count(expected)==1
      end
    end
    domain_count+=h['mitm'].size
    opts=args.values.map{|o|o['type']=='select' ? o['options'].map{|i|i['value']} : [true,false]}
    (opts.empty? ? [[]] : opts.first.product(*opts.drop(1))).each do |row|
      params=args.keys.zip(row).to_h
      app.fetch('rules',[]).each do |rule|
        value=wave_render(rule,params)
        raise value unless value.count('(')==value.count(')') && value.match?(/,REJECT(?:-DROP|-NO-DROP)?(?:,no-resolve)?(?:,no-track|,pre-matching)?\z/)
        raise value if value.include?('pre-matching') && value.match?(/PROTOCOL,|USER-AGENT|URL-REGEX/)
      end
      h.fetch('mock',[]).each do |r|
        pat=wave_render(r['match'],params)
        Regexp.new(pat)
        JSON.parse(r['text']) if r.key?('text')
      end
      cases+=1
    end
  end
  puts "#{cases} first-wave option combinations checked across #{domain_count} host entries"
  %w[Amap JD].zip([[30,23],[5,1]]).each do |name,counts|
    addresses=REVIEWED_NETWORK[name].join.scan(/IP-CIDR,([^,]+),(?:REJECT-NO-DROP,)?no-resolve/).flatten
    raise name unless addresses.uniq.size==counts.sum
    ips=addresses.map{|ip|IPAddr.new(ip)}
    raise name unless [32,128].map{|n|ips.count{|ip|ip.prefix==n}}==counts
  end
  raise unless REVIEWED_NETWORK['Amap'].grep(/IP-CIDR/).all?{|r|r.include?('(NOT,((DOMAIN-REGEX,.)))') && r.include?('(DST-PORT,443),(DST-PORT,80)')}
  raise unless REVIEWED_NETWORK['DiDi'].grep(/DST-PORT,25641/).size==3
  tests=[
    ['DiDi','activity','res.xiaojukeji.com/resapi/activity/xpget?x=1','res.xiaojukeji.com/resapi/activity/xpgetExtra'],
    ['DiDi','preload','res.xiaojukeji.com/resapi/activity/getPreload','res.xiaojukeji.com/resapi/activity/getPasMultiNotices'],
    ['JD','image_filter','m.360buyimg.com/mobilecms/s1080x1600_jfs/foo','m.360buyimg.com/mobilecms/s800x800_jfs/a.jpg'],
    ['NetEaseMusic','delivery','interface5.music.163.com/eapi/delivery/batch-deliver','interface5.music.163.com/eapi/song/detail'],
    ['Umetrip','startup_filter','startup.umetrip.com/gateway/api/umetrip/native','startup.umetrip.com/gateway/api/umetrip/nativeExtra']
  ]
  tests.each do |name,key,hit,miss|
    [apps[name],all].each do |doc|
      params=doc.fetch('arguments',{}).transform_values{|arg|arg['default']}
      id=doc==all ? name.downcase+'_'+key : key
      (name=='JD' ? ['^','a^'] : ['^']).each do |choice|
        params[id]=choice
        matches=doc['http']['mock'].map{|r|Regexp.new(wave_render(r['match'],params))}
        raise hit unless matches.count{|m|m.match?('https://'+hit)}==(choice=='^' ? 1 : 0)
        raise miss if matches.any?{|m|m.match?('https://'+miss)}
      end
    end
  end
  jd=apps['JD']['http']['body-rewrite'].map{|r|p,q=r.split(' response-jq ',2);[Regexp.new(p),q]}
  hosts=%w[api.m.jd.com beta-api.m.jd.com squnit-api.m.jd.com]
  hosts.each do |host|
    %w[login pay orderList startOther].each{|op|raise op if jd.any?{|p,_|p.match?("https://#{host}/client.action?functionId=#{op}")}}
  end
  data={'images'=>[1],'fixedDisplayTime'=>3,'showTimesDaily'=>2,'showStartMins'=>'4','countdown'=>5,'order'=>{'images'=>[7],'countdown'=>30}}
  expected=data.merge('images'=>[],'fixedDisplayTime'=>0,'showTimesDaily'=>0,'showStartMins'=>'999999','countdown'=>0)
  cfg={'data'=>{'JDAdsCore'=>{'adDegradationConfig'=>{'degraded'=>'0'}},'JDAD'=>{'chainOptimization'=>{'enable'=>'1'}},'JDCart'=>{'keep'=>true}}}
  out=JSON.parse(cfg.to_json)
  out['data']['JDAdsCore']['adDegradationConfig']['degraded']='1'
  out['data']['JDAD']['chainOptimization']['enable']='0'
  {'functionId=basicConfig'=>[cfg,out],'x=1&functionId=start'=>[data,expected],'functionId=startup&x=1'=>[{'data'=>data},{'data'=>expected}],''=>[data,expected]}.each do |query,(src,dst)|
    hosts.each do |host|
      rows=jd.select{|pat,_|pat.match?("https://#{host}/client.action?#{query}")}
      raise query unless rows.size==1
      inputs=[src,{'images'=>[1],'countdown'=>3},{'data'=>{'order'=>1}},false,nil,[]]
      [true,false].each do |enabled|
        filter=wave_render(rows.first.last,{'splash_clean'=>enabled})
        stdout,err,status=Open3.capture3('jq','-c',filter,stdin_data: inputs.map(&:to_json).join("\n"))
        raise err unless status.success?
        raise query unless stdout.lines.map{|l|JSON.parse(l)}==[enabled ? dst : src]+inputs.drop(1)
      end
    end
  end
  puts 'Wave 1: host scopes, switch isolation and 144 JD response cases passed'
end
wave_checks
