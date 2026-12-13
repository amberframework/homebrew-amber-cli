# frozen_string_literal: true
require_relative 'update_formula'

def refuses
  yield
  raise 'Expected refusal'
rescue ArgumentError
  true
end

source = File.read('Formula/amber-cli.rb')
darwin, linux = 'a' * 64, 'b' * 64
result = FormulaUpdate.render(source, 'v2.0.8', darwin, linux)
raise 'Version' unless result.include?('version "2.0.8"')
raise 'Darwin SHA' unless result.include?("v2.0.8/amber_cli-darwin-arm64.tar.gz\"\n      sha256 \"#{darwin}\"")
raise 'Linux SHA' unless result.include?("v2.0.8/amber_cli-linux-x86_64.tar.gz\"\n      sha256 \"#{linux}\"")
raise 'Idempotence' unless FormulaUpdate.render(result, '2.0.8', darwin, linux) == result
[nil, '', 'a'*63, 'a'*65, 'g'*64].each do |bad|
  refuses { FormulaUpdate.render(source, '2.0.8', bad, linux) }
  refuses { FormulaUpdate.render(source, '2.0.8', darwin, bad) }
end
[nil, '', 'v2.0', 'v2.0.8/'].each { |bad| refuses { FormulaUpdate.render(source, bad, darwin, linux) } }
refuses { FormulaUpdate.render(source.sub('darwin-arm64','different'), '2.0.8', darwin,linux) }
refuses { FormulaUpdate.render(source + source, '2.0.8', darwin,linux) }
puts 'Formula update and refusal cases passed'
