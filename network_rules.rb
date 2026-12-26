require 'yaml'
# nethao/openwrt-shortdrama-adblock @ 6323c40c88f8e8da84245f3ddd96fdf64e6595b8
# Network gates match both TCP and UDP when enabled, neither when disabled.
def network_gate(key, predicate)
  'AND,(('+'${args.'+key+'},((NETWORK,TCP),(NETWORK,UDP))),('+predicate+'))'
end

def shortdrama_rules
  source=YAML.safe_load(File.read('upstream/nethao/shortdrama-adblock.yaml')).fetch('payload')
  raise 'Review upstream groups' unless source.size==38
  source.each_with_index.map do |rule,i|
    case i+1
    when 1 then network_gate('quic_filter',rule)+',REJECT'
    when 2..4 then network_gate('port_filter',rule)+',REJECT'
    when 5..11 then network_gate('httpdns_filter',rule.sub('IP-CIDR6,','IP-CIDR,'))+',${args.httpdns_policy}'
    else
      group,policy=case i+1
      when 12..15 then %w[core_filter ad_policy]
      when 16..17 then %w[game_filter ad_policy]
      when 18..30 then %w[promo_filter ad_policy]
      else %w[log_filter log_policy]
      end
      type,value=rule.split(',',2)
      pattern=case type
      when 'DOMAIN-REGEX' then value.delete_prefix('^')
      when 'DOMAIN-KEYWORD' then '.*'+Regexp.escape(value).gsub('\\-','-')+'.*$'
      when 'DOMAIN-SUFFIX' then '([a-z0-9-]+\\.)*'+value.gsub('.','\\.')+'$'
      else raise rule
      end
      'DOMAIN-REGEX,${args.'+group+'}'+pattern+',${args.'+policy+'}'
    end
  end.push(network_gate('httpdns_filter','DOMAIN,dig.zjurl.cn')+',${args.httpdns_policy}').uniq
end
