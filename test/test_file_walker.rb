# frozen_string_literal: true
require_relative 'test_helper'
require 'tmpdir'
require 'ruby_wasm_docs_collector'

class TestFileWalker < Test::Unit::TestCase
  def setup
    @walker = RubyWasmDocsCollector::FileWalker.new(FIXTURE_REPO)
  end

  def test_each_entry_yields_rbs_files_with_sig_prefixed_suffix
    rbs = @walker.each_entry.to_a.select { |e| e[:kind] == :rbs }
    suffixes = rbs.map { |e| e[:source_suffix] }.sort
    assert_equal ['sig/open_uri', 'sig/ruby_wasm/build'], suffixes
  end

  def test_each_rbs_entry_has_absolute_path_and_relative_rel_path
    rbs = @walker.each_entry.find { |e| e[:source_suffix] == 'sig/open_uri' }
    assert_equal File.join(FIXTURE_REPO, 'sig/open_uri.rbs'), rbs[:path]
    assert_equal 'sig/open_uri.rbs', rbs[:rel_path]
  end

  def test_each_entry_yields_root_readme_with_readme_suffix
    entry = @walker.each_entry.find { |e| e[:source_suffix] == 'readme' }
    assert_equal :readme, entry[:kind]
    assert_equal File.join(FIXTURE_REPO, 'README.md'), entry[:path]
    assert_equal 'README.md', entry[:rel_path]
  end

  def test_each_entry_yields_docs_md_without_docs_prefix
    entry = @walker.each_entry.find { |e| e[:source_suffix] == 'api' }
    assert_equal :doc, entry[:kind]
    assert_equal File.join(FIXTURE_REPO, 'docs/api.md'), entry[:path]
  end

  def test_each_entry_yields_js_gem_readme
    entry = @walker.each_entry.find { |e| e[:source_suffix] == 'js-gem' }
    assert_equal :readme, entry[:kind]
    assert_equal File.join(FIXTURE_REPO, 'packages/gems/js/README.md'), entry[:path]
  end

  def test_returns_enumerator_without_block
    result = @walker.each_entry
    assert_kind_of Enumerator, result
  end

  def test_missing_sig_directory_logs_warning_and_continues
    Dir.mktmpdir do |tmp|
      File.write(File.join(tmp, 'README.md'), 'no sig dir')
      walker = RubyWasmDocsCollector::FileWalker.new(tmp)
      entries = nil
      _out, err = capture_subprocess_or_warnings { entries = walker.each_entry.to_a }
      assert_empty entries.select { |e| e[:kind] == :rbs }
      assert_not_nil entries.find { |e| e[:source_suffix] == 'readme' }
      assert_match(/sig.*not found/, err)
    end
  end

  private

  def capture_subprocess_or_warnings
    require 'stringio'
    original_stderr = $stderr
    $stderr = StringIO.new
    yield
    [nil, $stderr.string]
  ensure
    $stderr = original_stderr
  end
end
