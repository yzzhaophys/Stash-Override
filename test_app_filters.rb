require 'yaml'
require_relative 'app_filters'

def expand_filter(rule, params)
  rendered=rule.gsub(/\$\{args\.(\w+)\}/){params.fetch($1)}
  depth=0
  rendered.each_char do |c|
    depth+=1 if c=='('
    depth-=1 if c==')'
    raise rendered if depth<0
  end
  raise rendered unless depth.zero? && rendered.match?(/,REJECT(?:-DROP|-NO-DROP)?(?:,pre-matching|,no-track)?\z/)
  rendered
end

collection=YAML.safe_load(File.read('Collection/AdBlock.stoverride'))
cases=0
APP_QUIC.each_key do |name|
  app=YAML.safe_load(File.read("Override/#{name}.stoverride"))
  prefix=name.downcase+'_'
  filters=approved_filters(app)
  keys=APP_DNS.key?(name) ? %w[quic_filter httpdns_policy] : %w[quic_filter]
  keys.each do |key|
    opt=collection['arguments'].fetch(prefix+key)
    raise key unless opt.merge('title'=>app['arguments'][key]['title'])==app['arguments'][key]
  end
  choices=keys.map{|k|app['arguments'][k]['options'].map{|o|o['value']}}
  choices.first.product(*choices.drop(1)).each do |row|
    params=keys.zip(row).to_h
    filters.each do |rule|
      merged=rule.gsub('args.',"args.#{prefix}")
      raise rule unless collection['rules'].count(merged)==1
      rendered=expand_filter(rule,params)
      raise merged unless rendered==expand_filter(merged,params.transform_keys{|k|prefix+k})
      if rule.include?('httpdns_policy')
        host=rule.split(',')[2].delete_suffix(')')
        raise host unless APP_DNS[name].include?(host)
        choice=DNS_CHOICES.keys.index(row.last)
        gate=choice==2 ? 'AND' : 'OR'
        policy=choice==1 ? 'REJECT-DROP' : 'REJECT'
        policy='REJECT-NO-DROP,pre-matching' if row.last==JD_DNS_DEFAULT
        raise rendered unless rendered=="AND,((DOMAIN,#{host}),(#{gate},((NETWORK,TCP),(NETWORK,UDP)))),#{policy}"
      else
        raise rendered unless rendered.start_with?("AND,((#{row.first},((NETWORK,TCP),(NETWORK,UDP))),")
        raise rendered unless rendered.include?('DOMAIN-SUFFIX,') || rendered.include?('DOMAIN-WILDCARD,mquic-*.meituan.com')
      end
    end
    cases+=1
  end
end
puts "App filters: #{cases} option combinations passed in individual and combined overrides"
