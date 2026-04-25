require_relative 'file_walker'
require_relative 'formatter'

module RubyWasmDocsCollector
  class Collector
    SOURCE_PREFIX = 'ruby/ruby.wasm:docs'

    def initialize(config, file_walker: nil, formatter: nil)
      @repo_path = File.expand_path(config['repo_path'])
      abort "ruby.wasm repo not found: #{@repo_path}" unless Dir.exist?(@repo_path)
      @file_walker = file_walker || FileWalker.new(@repo_path)
      @formatter   = formatter   || Formatter.new
    end

    # since / before are ignored (content_hash handles idempotency at Store layer).
    # @return [Array<{content: String, source: String}>]
    def collect(since: nil, before: nil)
      @file_walker.each_entry.filter_map do |entry|
        content = @formatter.format(entry)
        next nil if content.nil?
        { content: content, source: "#{SOURCE_PREFIX}/#{entry[:source_suffix]}" }
      end
    end
  end
end
