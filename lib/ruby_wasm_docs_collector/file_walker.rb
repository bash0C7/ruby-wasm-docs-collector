module RubyWasmDocsCollector
  class FileWalker
    def initialize(repo_path)
      @repo_path = repo_path
    end

    # @yieldparam entry [Hash{kind: Symbol, path: String, rel_path: String, source_suffix: String}]
    # @return [Enumerator] if no block given
    def each_entry(&block)
      return enum_for(:each_entry) unless block_given?
      walk_rbs(&block)
      walk_root_readme(&block)
      walk_docs(&block)
      walk_js_gem(&block)
    end

    private

    def walk_rbs
      sig_dir = File.join(@repo_path, 'sig')
      unless Dir.exist?(sig_dir)
        warn "RubyWasmDocsCollector: sig/ not found in #{@repo_path}"
        return
      end
      Dir.glob(File.join(sig_dir, '**', '*.rbs')).sort.each do |path|
        rel    = path.sub(/\A#{Regexp.escape(@repo_path)}\//, '')
        suffix = rel.sub(/\.rbs\z/, '')
        yield(kind: :rbs, path: path, rel_path: rel, source_suffix: suffix)
      end
    end

    def walk_root_readme
      path = File.join(@repo_path, 'README.md')
      unless File.exist?(path)
        warn "RubyWasmDocsCollector: root README.md not found in #{@repo_path}"
        return
      end
      yield(kind: :readme, path: path, rel_path: 'README.md', source_suffix: 'readme')
    end

    def walk_docs
      docs_dir = File.join(@repo_path, 'docs')
      unless Dir.exist?(docs_dir)
        warn "RubyWasmDocsCollector: docs/ not found in #{@repo_path}"
        return
      end
      Dir.glob(File.join(docs_dir, '*.md')).sort.each do |path|
        name = File.basename(path, '.md')
        yield(kind: :doc, path: path, rel_path: "docs/#{File.basename(path)}", source_suffix: name)
      end
    end

    def walk_js_gem
      path = File.join(@repo_path, 'packages', 'gems', 'js', 'README.md')
      unless File.exist?(path)
        warn "RubyWasmDocsCollector: js gem README not found at #{path}"
        return
      end
      yield(kind: :readme, path: path, rel_path: 'packages/gems/js/README.md', source_suffix: 'js-gem')
    end
  end
end
