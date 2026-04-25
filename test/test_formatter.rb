# frozen_string_literal: true
require_relative 'test_helper'
require 'ruby_wasm_docs_collector'

class TestFormatter < Test::Unit::TestCase
  def setup
    @formatter = RubyWasmDocsCollector::Formatter.new
  end

  def test_rbs_gets_header_with_relative_path
    entry = {
      kind:     :rbs,
      path:     File.join(FIXTURE_REPO, 'sig/ruby_wasm/build.rbs'),
      rel_path: 'sig/ruby_wasm/build.rbs',
    }
    output = @formatter.format(entry)
    assert_match(/\A# RBS: sig\/ruby_wasm\/build\.rbs\n\n/, output)
    assert_match(/class Build/, output)
  end

  def test_md_passes_through_unchanged
    entry = {
      kind:     :doc,
      path:     File.join(FIXTURE_REPO, 'docs/api.md'),
      rel_path: 'docs/api.md',
    }
    output = @formatter.format(entry)
    assert_equal File.read(entry[:path], encoding: 'utf-8'), output
  end

  def test_readme_passes_through_unchanged
    entry = {
      kind:     :readme,
      path:     File.join(FIXTURE_REPO, 'README.md'),
      rel_path: 'README.md',
    }
    output = @formatter.format(entry)
    assert_equal File.read(entry[:path], encoding: 'utf-8'), output
  end

  def test_read_failure_returns_nil_and_warns
    entry = {
      kind:     :rbs,
      path:     '/nonexistent/file.rbs',
      rel_path: 'nonexistent/file.rbs',
    }
    original_stderr = $stderr
    require 'stringio'
    $stderr = StringIO.new
    result = @formatter.format(entry)
    assert_nil result
    assert_match(/read failed/, $stderr.string)
  ensure
    $stderr = original_stderr
  end
end
