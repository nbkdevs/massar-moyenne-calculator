FROM node:22-alpine
LABEL org.opencontainers.image.title="massar-moyenne" \
      org.opencontainers.image.description="Unofficial Moroccan grade calculator API and page: moyenne, bac average 50/25/25, national-exam mark needed, mentions, Code Massar format check, 2026-2027 calendar" \
      org.opencontainers.image.source="https://github.com/nbkdevs/massar-moyenne-calculator" \
      org.opencontainers.image.url="https://waliyemassar.com/" \
      org.opencontainers.image.documentation="https://waliyemassar.com/" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.vendor="Waliye Massar"
WORKDIR /app
# Build context: packages/ (the npm library is copied in, not downloaded)
COPY npm/package.json npm/README.md npm/LICENSE ./node_modules/massar-moyenne/
COPY npm/lib ./node_modules/massar-moyenne/lib
COPY docker/server.js ./
COPY docker/public ./public
ENV NODE_ENV=production PORT=8080
USER node
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
CMD ["node", "server.js"]
