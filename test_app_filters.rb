require 'yaml'
require_relative 'app_filters'
bundle=YAML.safe_load(File.read('Collection/AdBlock.stoverride'))
expected={
 'Bilibili'=>{'filter_hot'=>true},
 'ByteDance'=>{'ad_policy'=>'REJECT,pre-matching','game_filter'=>'^'},
 'Damai'=>{'filter_hot'=>true,'filter_mine_banner'=>true},
 'JD'=>{'image_filter'=>'^','splash_clean'=>true},
 'RedNote'=>{'domain_policy'=>'REJECT'}
}
%w[Taobao MeetYou Pinduoduo NetEaseMusic QQMusic].each{|n|expected[n]={'domain_policy'=>'REJECT-DROP'}}
seen=[]
Dir['Override/*.stoverride'].each do |file|
 app=YAML.safe_load(File.read(file))
 n=app['name']
 next if %w[Douyin FanqieNovel].include?(n)
 args=app.fetch('arguments',{})
 raise n unless args.transform_values{|o|o['default']}==expected.fetch(n,{})
 raise n unless app.to_json.scan(/\$\{args\.(\w+)\}/).flatten.uniq.sort==args.keys.sort
 ids={}
 args.each do |key,opt|
  id=(key=='ad_policy' ? 'fanqienovel' : n.downcase)+'_'+key
  ids[key]=id
  seen<<id
  raise id unless bundle['arguments'][id].merge('title'=>opt['title'])==opt
  if key=='domain_policy'
   raise id unless opt['options'].map{|o|o['value']}.sort==%w[REJECT REJECT-DROP]
  end
 end
 approved_network(app)
 app.fetch('rules',[]).each do |rule|
  r=rule.gsub(/args\.(\w+)/){'args.'+ids.fetch($1)}
  raise r unless bundle['rules'].count(r)==1
  raise r if r.include?('((NETWORK,TCP),(NETWORK,UDP))')
  raise r unless r.count('(')==r.count(')')
 end
 app.fetch('http',{}).each do |field,rows|
  rows.each do |row|
   v=JSON.parse(row.to_json.gsub(/\$\{args\.(\w+)\}/){'$'+'{args.'+ids.fetch($1)+'}'})
   raise field unless bundle['http'][field].count(v)==1
  end
 end
end
raise unless seen.sort==bundle['arguments'].keys.sort
puts "Single and combined rules, HTTP rewrites and #{seen.size} upstream parameters passed"
