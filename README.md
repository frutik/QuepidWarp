# quepid-warpsearch

A [Quepid](https://github.com/o19s/quepid) plugin that adds [WarpSearch](https://warpsearch.io)
to the case wizard: a **WarpSearch** tile next to Vespa, Qdrant and PostgreSQL.

It is a search engine plugin with no pages (Quepid's `docs/plugins.md`). It contributes one
mapper-based preset: requests go to WarpSearch's OpenSearch-compatible API,

```
POST https://api.warpsearch.io/compat/opensearch/<collection>/_search
```

with the OpenSearch Query DSL, an API key in a header, and Quepid's proxy on.

This is o19s/quepid#1870 as a plugin. That PR adds WarpSearch as a built-in engine
(`search_engine: "warpsearch"`, handled as `os` in the browser); here it is a preset of
Quepid's generic Search API engine, so Quepid's code is untouched.

## Install

Add to Quepid's `Gemfile.plugins`, then `bundle install` and restart (see Quepid's
`docs/plugins.md`):

```ruby
gem 'quepid-warpsearch', git: 'https://github.com/<you>/quepid-warpsearch'
```

## Set up a case

1. New case → **Create a new Search Endpoint** → **WarpSearch**.
2. Replace `YOUR_COLLECTION` in the URL with your collection's name.
3. In **Custom Headers**, replace `ws_live_REPLACE_ME` with an API key. Use a key with the
   read-only **`viewer`** role: custom headers are stored on the endpoint and visible to
   everyone it is shared with. WarpSearch also accepts `Authorization: ApiKey …` and
   `X-API-Key`; HTTP Basic is not supported.
4. Keep **Proxy requests through Quepid** on: WarpSearch only answers browser requests from
   origins its tenant allows for CORS.
5. Continue: Quepid runs `{"query": {"match_all": {}}, "size": 1}` and lists the collection's
   fields so you can pick the title and other fields.

The default query is

```json
{ "query": { "multi_match": { "query": "#$query##", "fields": ["*"] } } }
```

## How results are mapped (`mappers/warpsearch.js`)

- Number of results: `hits.total.value` (or a bare-number `hits.total`).
- Docs: each hit's `_source` fields, plus `score` from `_score`; the doc id is the hit's `_id`.
- Result count: `size` is set from the try's Number of Results unless the query has one.
- Already-rated lookup ("Show only rated", Document Finder): an `ids` query on `_id`, or a
  `terms` query when the case's id field is a `_source` field.

## Compared with o19s/quepid#1870

- The endpoint's engine is Search API with the WarpSearch preset, not a separate
  `warpsearch` engine, so the query editor is the Search API one, not the OpenSearch one.
- No explain or highlighting either way: WarpSearch returns neither.
- Paging: one page of `size` results; "Peek at the next page" is not offered.
- Disabling the plugin in Admin → Plugins removes the tile; existing endpoints keep working,
  since each keeps its own copy of the mapper code.

## Tests

From Quepid, with the plugin installed:

```sh
docker compose exec app bin/rails test plugins/quepid-warpsearch/test
```
