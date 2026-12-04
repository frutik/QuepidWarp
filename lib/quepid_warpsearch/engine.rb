# frozen_string_literal: true

module QuepidWarpsearch
  # WarpSearch (https://warpsearch.io) as a search engine preset for Quepid's case wizard.
  # A Quepid plugin with no pages: it contributes one mapper-based search engine and its
  # logos. See README.md and Quepid's docs/plugins.md.
  class Engine < ::Rails::Engine
    isolate_namespace QuepidWarpsearch

    SEARCH_ENGINE = {
      id:                           'warpsearch',
      name:                         'WarpSearch',
      logo:                         'warpsearch',
      api_method:                   'POST',
      # WarpSearch only answers browser requests from origins its tenant lists for CORS.
      proxy_requests:               true,
      # The compatible APIs take the key in a header, never HTTP Basic.
      supports_basic_auth:          false,
      # No numeric pagination params: requestArgsMapper sets "size" (see mappers/warpsearch.js).
      supports_pagination:          false,
      supports_request_args_mapper: true,
      supports_rated_docs_lookup:   true,
      search_url:                   'https://api.warpsearch.io/compat/opensearch/YOUR_COLLECTION/_search',
      url_format:                   'https://api.warpsearch.io/compat/opensearch/<collection>/_search',
      query_params:                 JSON.pretty_generate(query: { multi_match: { query: '#$query##', fields: [ '*' ] } }),
      custom_headers:               JSON.pretty_generate(Authorization: 'Bearer ws_live_REPLACE_ME'),
      header_type:                  'Custom',
      id_field:                     'id', # the hit's _id, set by docsMapper
      title_field:                  'title',
      test_query:                   JSON.generate(query: { match_all: {} }, size: 1),
      additional_fields:            [],
      mapper_file:                  'mappers/warpsearch.js',
    }.freeze

    initializer 'quepid_warpsearch.register' do
      Quepid::Plugins.register(
        name:           'warpsearch',
        types:          [ :search_engine ],
        vendor:         'WarpSearch',
        repository:     'https://github.com/frutik/QuepidWarp',
        description:    'WarpSearch search engine preset: its OpenSearch-compatible API, an API-key header and the proxy.',
        engine:         self,
        quepid_api:     1,
        search_engines: [ SEARCH_ENGINE ]
      )
    end
  end
end
