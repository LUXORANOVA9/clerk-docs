FROM oven/bun:1-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb* pnpm-lock.yaml* ./
RUN bun install --frozen-lockfile || bun install
COPY . .
RUN bun run build

FROM caddy:2-alpine AS runtime
COPY --from=builder /app/dist /usr/share/caddy
RUN printf '%s\n' \
  ':80 {' \
  '  encode zstd gzip' \
  '  root * /usr/share/caddy' \
  '  redir / /quickstart 301' \
  '  try_files {path} {path}/ {path}.html /index.html' \
  '  file_server' \
  '  header /_public/* Cache-Control "public, max-age=31536000, immutable"' \
  '}' > /etc/caddy/Caddyfile
EXPOSE 80
