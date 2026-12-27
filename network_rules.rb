require 'yaml'
# nethao/openwrt-shortdrama-adblock @ 6323c40c88f8e8da84245f3ddd96fdf64e6595b8
def shortdrama_rules
  source=YAML.safe_load(File.read('upstream/nethao/shortdrama-adblock.yaml')).fetch('payload')
  raise 'Review upstream groups' unless source.size==38
  source.each_with_index.map do |rule,i|
    case i+1
    when 1..7 then rule+',REJECT'
    when 8..11 then rule.sub('IP-CIDR6,','IP-CIDR,').sub(',no-resolve',',REJECT,no-resolve')
    else
      group=(16..17).include?(i+1) ? '${args.game_filter}' : '^'
      policy=i+1>=31 ? 'REJECT,pre-matching' : '${args.ad_policy}'
      type,value=rule.split(',',2)
      pattern=case type
      when 'DOMAIN-REGEX' then value.delete_prefix('^')
      when 'DOMAIN-KEYWORD' then '.*'+Regexp.escape(value).gsub('\\-','-')+'.*$'
      when 'DOMAIN-SUFFIX' then '([a-z0-9-]+\\.)*'+value.gsub('.','\\.')+'$'
      else raise rule
      end
      'DOMAIN-REGEX,'+group+pattern+','+policy
    end
  end.push('DOMAIN,dig.zjurl.cn,REJECT').uniq
end
