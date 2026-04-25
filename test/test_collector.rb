# frozen_string_literal: true
require_relative 'test_helper'
require 'ruby_wasm_docs_collector'

class TestCollector < Test::Unit::TestCase
  def setup
    @config    = { 'repo_path' => FIXTURE_REPO }
    @collector = RubyWasmDocsCollector::Collector.new(@config)
  end

  def test_collect_returns_records_with_expected_source_values
    records = @collector.collect
    sources = records.map { |r| r[:source] }.sort
    expected = [
      'ruby/ruby.wasm:docs/api',
      'ruby/ruby.wasm:docs/js-gem',
      'ruby/ruby.wasm:docs/readme',
      'ruby/ruby.wasm:docs/sig/open_uri',
      'ruby/ruby.wasm:docs/sig/ruby_wasm/build',
    ]
    assert_equal expected, sources
  end

  def test_collect_returns_content_strings
    records = @collector.collect
    records.each do |r|
      assert_kind_of String, r[:content]
      assert_not_empty r[:content]
    end
  end

  def test_rbs_record_starts_with_rbs_header
    records = @collector.collect
    rbs = records.find { |r| r[:source] == 'ruby/ruby.wasm:docs/sig/ruby_wasm/build' }
    assert_match(/\A# RBS: sig\/ruby_wasm\/build\.rbs\n\n/, rbs[:content])
  end

  def test_collect_ignores_since_and_before_arguments
    records_a = @collector.collect(since: '2026-01-01', before: '2026-04-01')
    records_b = @collector.collect
    assert_equal records_a.map { |r| r[:source] }.sort,
                 records_b.map { |r| r[:source] }.sort
  end

  def test_raises_system_exit_when_repo_path_missing
    assert_raise(SystemExit) do
      RubyWasmDocsCollector::Collector.new({ 'repo_path' => '/nonexistent/path/here' })
    end
  end
end
