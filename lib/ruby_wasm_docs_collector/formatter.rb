module RubyWasmDocsCollector
  class Formatter
    # @param entry [Hash{kind: Symbol, path: String, rel_path: String}]
    # @return [String, nil] content or nil on read failure
    def format(entry)
      content = File.read(entry[:path], encoding: 'utf-8')
      case entry[:kind]
      when :rbs
        "# RBS: #{entry[:rel_path]}\n\n#{content}"
      when :readme, :doc
        content
      end
    rescue => e
      warn "RubyWasmDocsCollector: read failed: #{entry[:path]} (#{e.message})"
      nil
    end
  end
end
