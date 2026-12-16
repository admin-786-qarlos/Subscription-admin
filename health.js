export async function onRequestGet({ env }) {
  const out = { db: false, tables: 0, encryptionKey: false, sessionSecret: false };
  try {
    const row = await env.DB.prepare(
      "SELECT COUNT(*) AS n FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '\\_cf%' ESCAPE '\\' AND name NOT LIKE 'd1_%'"
    ).first();
    out.db = true;
    out.tables = row.n;
  } catch {}
  try {
    out.encryptionKey = atob(env.ENCRYPTION_KEY || "").length === 32;
  } catch {}
  out.sessionSecret = (env.SESSION_SECRET || "").length >= 32;
  return Response.json(out, { headers: { "Cache-Control": "no-store" } });
}
