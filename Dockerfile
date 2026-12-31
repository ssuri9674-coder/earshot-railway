FROM node:22-bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    EARSHOT_THREADS=1 \
    OPENBLAS_NUM_THREADS=1 \
    OMP_NUM_THREADS=1 \
    EARSHOT_HOME=/data/earshot \
    PATH="/opt/venv/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-venv python3-pip ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/python -m pip install --upgrade pip \
    && /opt/venv/bin/python -m pip install \
       "earshot[mcp] @ git+https://github.com/Leonxlnx/earshot"

RUN npm install --global supergateway \
    && mkdir -p /data/earshot /data/outputs \
    && chown -R node:node /data

WORKDIR /data

# Supergateway bridges Earshot's stdio MCP server to remote Streamable HTTP.
# Railway supplies PORT. MCP_API_KEY is required; do not hard-code it here.
CMD ["sh", "-c", "test -n \"$MCP_API_KEY\" || { echo 'ERROR: MCP_API_KEY is required' >&2; exit 1; }; exec supergateway --stdio 'earshot mcp' --outputTransport streamableHttp --host 0.0.0.0 --port \"${PORT:-8000}\" --streamableHttpPath /mcp --apiKey \"$MCP_API_KEY\" --healthEndpoint /healthz"]
