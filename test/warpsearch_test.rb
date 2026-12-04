# frozen_string_literal: true

# Run from Quepid with the plugin installed (Gemfile.plugins):
#   bin/rails test plugins/quepid-warpsearch/test
require 'test_helper'

class WarpsearchPluginTest < ActiveSupport::TestCase
  RESPONSE = {
    took: 3,
    hits: {
      total: { value: 42, relation: 'eq' },
      hits:  [
        { _id: 'b1', _score: 7.5, _source: { title: 'Dune', id: 'shadow', author: 'Herbert' } },
        { _id: 'b2', _score: 6.1, _source: { title: 'Emma' } },
      ],
    },
  }.to_json

  let(:preset) { MapperBasedSearchEngine.find('warpsearch') }
  let(:executor) { V8MapperExecutor.new(Rails.root.join('lib/mapper_code_logic.js')) }

  test 'is registered as a plugin with a search engine and no pages' do
    plugin = Quepid::Plugins.find('warpsearch')

    assert plugin
    assert_not_predicate plugin, :pages?
    assert_equal 'quepid-warpsearch', plugin.gem_name
  end

  test 'offers the WarpSearch preset to the case wizard' do
    assert_equal 'WarpSearch', preset.name
    assert_equal 'searchapi', preset.search_engine
    assert_equal 'POST', preset.api_method
    assert preset.proxy_requests
    assert_not preset.supports_basic_auth
    assert_equal 'Bearer ws_live_REPLACE_ME', JSON.parse(preset.custom_headers)['Authorization']
    assert_equal '#$query##', JSON.parse(preset.query_params).dig('query', 'multi_match', 'query')
    assert Rails.application.assets.load_path.find('warpsearch-icon.png')
  end

  test 'maps an OpenSearch response to docs keyed by _id' do
    docs = executor.extract_docs(preset.mapper_code, RESPONSE)

    assert_equal %w[b1 b2], docs.pluck('id')
    assert_equal 'Dune', docs.first['title']
    assert_in_delta 7.5, docs.first['score']
    assert_equal 'Herbert', docs.first.dig('fields', 'author')
    assert_equal 42, executor.extract_number_of_results(preset.mapper_code, RESPONSE)
  end

  test 'reads a bare-number total and a missing total' do
    assert_equal 5, executor.extract_number_of_results(preset.mapper_code, { hits: { total: 5, hits: [] } }.to_json)
    assert_equal 0, executor.extract_number_of_results(preset.mapper_code, { hits: { hits: [] } }.to_json)
  end

  test 'sets a numeric size unless the query has one' do
    assert_equal 10, executor.apply_request_args_mapper(preset.mapper_code, { 'query' => {} }, 10)['size']
    assert_equal 3, executor.apply_request_args_mapper(preset.mapper_code, { 'size' => 3 }, 10)['size']
  end

  test 'looks up rated documents by _id or by a source field' do
    context = MiniRacer::Context.new
    context.eval(preset.mapper_code)

    by_id = JSON.parse(context.eval('ratedDocsQueryParamsMapper(["b1", "b2"], "id")'))
    assert_equal({ 'ids' => { 'values' => %w[b1 b2] } }, by_id['query'])
    assert_equal 2, by_id['size']

    by_field = JSON.parse(context.eval('ratedDocsQueryParamsMapper(["9"], "isbn")'))
    assert_equal({ 'terms' => { 'isbn' => [ '9' ] } }, by_field['query'])
  end
end
