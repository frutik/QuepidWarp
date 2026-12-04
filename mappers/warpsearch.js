// Mappers for WarpSearch's OpenSearch-compatible API
// (POST https://api.warpsearch.io/compat/opensearch/<collection>/_search). The response is an
// OpenSearch search response: { hits: { total: { value }, hits: [{ _id, _score, _source }] } }.

// hits.total is { value, relation } in OpenSearch 2.x and a bare number in older dialects.
numberOfResultsMapper = function (data) {
  const total = data.hits && data.hits.total;
  if (total === undefined || total === null) return (data.hits && data.hits.hits || []).length;
  return typeof total === 'object' ? total.value : total;
};

// _source fields are spread onto the doc so field_spec can name them directly (e.g. "title"),
// and kept under "fields" for Quepid's server-side snapshot storage. "id" is the hit's _id,
// assigned after the spread so a _source field called "id" cannot shadow it.
docsMapper = function (data) {
  const docs = [];
  (data.hits && data.hits.hits || []).forEach(function (hit) {
    const fields = Object.assign({}, hit._source);
    fields.score = hit._score;
    docs.push(Object.assign({ fields }, fields, { id: String(hit._id) }));
  });
  return docs;
};

// The Try's "Number of Results to Show" becomes a numeric "size" when the query has none.
// Not pagination_hits_param: splainer-search would send it as a string ("10").
requestArgsMapper = function (args, numberOfRows) {
  const size = Number(numberOfRows);
  if (!Object.hasOwn(args, 'size') && Number.isFinite(size)) {
    args.size = size;
  }
  return args;
};

// Looks up exactly the rated documents, for "Show only rated" and "Already Rated Documents".
// idField "id" is the hit's _id (an ids query); any other name is a _source field (terms).
ratedDocsQueryParamsMapper = function (ratedIds, idField) {
  const ids = ratedIds.map(function (id) { return String(id); });
  const query = idField === 'id'
    ? { ids: { values: ids } }
    : { terms: { [idField]: ids } };
  return JSON.stringify({ query: query, size: Math.max(ids.length, 1) });
};
