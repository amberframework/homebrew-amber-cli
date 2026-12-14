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

require 'tmpdir'
require 'digest'

def expect_rejection(reason)
  yield
  raise "Expected #{reason}"
rescue ArgumentError => e
  raise unless e.message == reason
end

declaration = source.lines.find { |line| line.start_with?('  version "') }
raise 'Missing fixture version' unless declaration
[0, 2].each do |count|
  fixture = source.sub(declaration, declaration * count)
  expect_rejection('Expected one formula version') do
    FormulaUpdate.render(fixture, '2.0.8', darwin, linux)
  end
end

%w[darwin-arm64 linux-x86_64].each do |target|
  lines = source.lines
  start = lines.index { |line| line.include?("/amber_cli-#{target}.tar.gz") }
  pair = lines.fetch(start) + lines.fetch(start + 1)
  [0, 2].each do |count|
    fixture = source.sub(pair, pair * count)
    expect_rejection("Expected one #{target} URL and checksum") do
      FormulaUpdate.render(fixture, '2.0.8', darwin, linux)
    end
  end
end

Dir.mktmpdir do |dir|
  Dir.chdir(dir) do
    file = 'formula.rb'
    File.write(file, source)
    archives = %w[amber_cli-darwin-arm64.tar.gz amber_cli-linux-x86_64.tar.gz]
    sums = archives.map do |archive|
      File.binwrite(archive, "fixture #{archive}\x00")
      sum = Digest::SHA256.file(archive).hexdigest
      File.write("#{archive}.sha256", "#{sum}  #{archive}\n")
      sum
    end
    archives.each do |archive|
      checksum = "#{archive}.sha256"
      original = File.read(checksum)
      {'missing checksum'=>nil, 'malformed checksum'=>'x'*64, 'checksum mismatch'=>'f'*64,
       'malformed checksum file'=>original+original}.each do |reason, value|
        value ? File.write(checksum,value) : File.unlink(checksum)
        message = reason == 'malformed checksum file' ? 'malformed checksum' : reason
        expect_rejection("#{archive}: #{message}") { FormulaUpdate.update(file, '2.0.8') }
        raise 'Changed after refusal' unless File.read(file) == source
        File.write(checksum,original)
      end
      bytes = File.binread(archive)
      File.unlink(archive)
      expect_rejection("#{archive}: missing archive") { FormulaUpdate.update(file, '2.0.8') }
      raise 'Changed before verification' unless File.read(file) == source
      File.binwrite(archive, bytes)
    end
    FormulaUpdate.update(file, '2.0.8')
    raise 'Verified formula mismatch' unless File.read(file) == FormulaUpdate.render(source, '2.0.8', *sums)
  end
end
puts 'Verified both platform archives and independent platform boundaries'

require 'open3'
require 'fileutils'
def git(*args)
  value, status = Open3.capture2e('git', *args)
  abort value unless status.success?
  value.strip
end

Dir.mktmpdir do |dir|
  Dir.chdir(dir) do
    git('init', '--bare', 'origin.git')
    git('init', '-b', 'main', 'tap')
    Dir.chdir('tap') do
      git('remote', 'add', 'origin', File.join(dir, 'origin.git'))
      git('config', 'user.name', 'AgentC')
      git('config', 'user.email', 'agent_c@agentc.consulting')
      git('config', 'push.autoSetupRemote', 'true')
      FileUtils.mkdir_p('Formula')
      file = 'Formula/amber-cli.rb'
      File.write(file, source)
      git('add', file)
      git('commit', '-m', 'Initial formula')
      git('push')
      base = git('rev-parse', 'HEAD')
      env = {'GITHUB_RUN_ID'=>'43','GITHUB_RUN_ATTEMPT'=>'1','GITHUB_SERVER_URL'=>'https://github.com',
             'GITHUB_REPOSITORY'=>'example/tap','GITHUB_STEP_SUMMARY'=>'summary'}
      FormulaUpdate.publish('2.0.8', env)
      raise 'Unexpected publication' unless git('ls-remote','--heads','origin').lines.length == 1 && !File.exist?('summary')
      File.write('unrelated', 'leave this file alone')
      File.write(file, result)
      FormulaUpdate.publish('2.0.8', env)
      branch = 'formula/amber-cli-2.0.8-43-1'
      raise 'Wrong branch' unless git('branch','--show-current') == branch
      raise 'Changed main' unless git('ls-remote','origin','refs/heads/main').split.first == base
      tip = git('ls-remote','origin',"refs/heads/#{branch}").split.first
      raise 'Unexpected pushed commit' unless tip == git('rev-parse','HEAD') && git('rev-parse','HEAD^') == base
      raise 'Extra files' unless git('diff','--name-only',base,tip) == file
      raise 'Wrong formula' unless git('show',"#{tip}:#{file}") == result.strip
      raise 'Wrong link' unless File.read('summary').include?("https://github.com/example/tap/compare/#{branch}?expand=1")
    end
  end
end
puts 'Unchanged and changed formula publication passed'
