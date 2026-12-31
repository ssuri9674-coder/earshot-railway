# Earshot → Claude Web via Railway (Free-tier profile)

## Important limitation
This deployment installs Earshot's base generator + MCP tools, not the optional listening-model stack. Earshot's `listen` extra downloads about 1.1 GB and occupies about 2.2 GB on disk. Railway Free currently provides up to 0.5 GB RAM and one 0.5 GB volume, so the full listening stack cannot fit. This image intentionally installs `earshot[mcp]` only. Sound generation, catalogue, build without model-based listening, and film sound-bank tools remain available. `describe`, `match`, `rank`, `timeline`, etc. that need the optional models will not be available until you move to larger hosting and install `earshot[listen,mcp]`.

## Deploy from an Android phone

1. Download/extract this ZIP on your phone.
2. Create a new public GitHub repository, e.g. `earshot-railway`.
3. Upload the contents of this folder to the repository root (Dockerfile, railway.toml, .dockerignore, README-ID.md). Do not upload secrets.
4. Open https://railway.com/ and sign in with GitHub.
5. New Project → Deploy from GitHub Repo → select `earshot-railway`.
6. In the Railway service, open Variables and add:
   - `MCP_API_KEY` = a long random secret (at least 32 random characters). Generate one with a password manager. Never put it in GitHub or share it in chat.
   - `EARSHOT_THREADS` = `1`
   - `OPENBLAS_NUM_THREADS` = `1`
   - `EARSHOT_HOME` = `/data/earshot`
7. Open Settings → Volumes → Add Volume. Mount path: `/data`.
8. Open Settings → Networking → Generate Domain.
9. Deploy / Redeploy. Wait for the health check to pass.
10. Copy the generated domain, e.g. `https://YOUR-SERVICE.up.railway.app`. The MCP endpoint is that domain plus `/mcp`.

## Connect Claude Web

In Claude Web:
1. Settings → Connectors (or Customize → Connectors, UI wording can vary).
2. Add custom connector.
3. Name: `Earshot`.
4. MCP URL: `https://YOUR-SERVICE.up.railway.app/mcp`.
5. Authentication: API key.
6. Header: `Authorization: Bearer YOUR_MCP_API_KEY` (if Claude asks for a key only, paste the key and choose Bearer authentication).
7. Save, then enable the connector in a chat.

Do not include `/healthz` in the connector URL. Never publish the API key.

## Test

Open `https://YOUR-SERVICE.up.railway.app/healthz` in a browser. Expected response: `ok`.

The health endpoint is intentionally public and only confirms the gateway process is up. MCP calls to `/mcp` require the API key.

## Persistent output files

The Railway volume is mounted at `/data`. Ask Claude to write generated audio under `/data/outputs/`, for example:
- `/data/outputs/scene_01_ambience.wav`
- `/data/outputs/scene_01_footsteps.wav`

The volume persists across container restarts and redeploys while the volume remains attached. It is only 0.5 GB on the Free plan. Download files using a separate authenticated file-transfer method you set up; this package does not expose a public file browser or download endpoint.

## Railway Free-tier behaviour and cost

Railway Free includes $5 of monthly resource usage, up to 0.5 GB RAM per service and one 0.5 GB volume. Services sleep after roughly 5–10 minutes without outbound traffic and wake on the next request. When the monthly resource credit is exhausted, the service stops until the next cycle or upgrade. The 0.5 GB volume is persistent storage, but it is not enough for Earshot listening models.

## Security
- Keep `MCP_API_KEY` private.
- If the key leaks, rotate it in Railway Variables and redeploy.
- Do not remove API-key authentication.
- Do not commit `.env` files or keys to GitHub.
- The public `/healthz` endpoint reveals only a simple health response.

## What this does / does not do
- Does: installs Earshot base package and MCP server; Supergateway converts stdio MCP to Streamable HTTP; protects `/mcp` with a bearer API key; provides persistent `/data` paths.
- Does not: install optional 2.2 GB listening models; expose a download UI for generated files; keep a Free service awake 24/7; create a Railway account or deploy on your behalf.
