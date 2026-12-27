require 'json'
# Exact, reviewed fixed filters. Changes to network scope require review.
REVIEWED_NETWORK=JSON.parse(File.read(File.join(__dir__,'reviewed_network.json'))).freeze
def approved_network(app)
  name=app.fetch('name')
  expected=name=='AdBlock' ? REVIEWED_NETWORK.values.flatten : REVIEWED_NETWORK.fetch(name,[])
  expected.each do |rule|
    raise rule unless app.fetch('rules').count(rule)==1
    raise rule if rule.include?('args.')
    raise rule unless rule.match?(/,REJECT(?:-NO-DROP|-DROP)?(?:,no-resolve)?(?:,pre-matching|,no-track)?\z/)
  end
  expected
end
