// core/cube/cube.js — WP2.2
module.exports = {
  // Pre-aggregation tazeleme açık: refresh_key.every kovalanır.
  // Saniye cinsinden tarama; gerçek cadence her pre-agg'ın refresh_key'inde.
  scheduledRefreshTimer: 30,

  // SQL API auth — credential env'den (secret hardcode YOK).
  checkSqlAuth: async (req, user) => {
    const expectedUser = process.env.CUBEJS_SQL_USER;
    const expectedPass = process.env.CUBEJS_SQL_PASSWORD;
    if (user && user === expectedUser) {
      return { password: expectedPass, securityContext: { role: 'bi_readonly' } };
    }
    throw new Error('Unauthorized SQL API user');
  },

  // SQL kullanıcısı değiştirilemez (governance).
  canSwitchSqlUser: async () => false,

  // Tüketim sıkılaştırma: hard row-limit (canlı DB / DoS koruma — 11.4).
  queryRewrite: (query, { securityContext }) => {
    const MAX_ROWS = Number(process.env.CUBEJS_SQL_MAX_ROWS || 5000);
    if (!query.limit || query.limit > MAX_ROWS) {
      query.limit = MAX_ROWS;
    }
    return query;
  },
};
