# Upstream's production PocketBase image (pocketbase/Dockerfile) with this commit's migrations
# baked in. Upstream mounts pb_migrations/ from a checkout; baking them in means the server only
# pulls images, and the schema always matches the app image built from the same commit.
# `base` is supplied by fork/docker-bake.hcl.
FROM base
COPY --chown=pocketbase:pocketbase pb_migrations /pb/pb_migrations
CMD ["/pb/pocketbase", "serve", "--http=0.0.0.0:8090", "--encryptionEnv=PB_ENCRYPTION_KEY", "--migrationsDir=/pb/pb_migrations"]
