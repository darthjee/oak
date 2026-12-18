# Fix the dev image build

`dockerfiles/oak/Dockerfile` copies `source/package.json`, which was deleted in #230, so `base_build` fails on any machine without a cached image. Remove the `COPY ... package.json` and `RUN yarn install` lines. The frontend has its own image, and planning confirmed that the specs pass without them.

Leave the `yarn` calls in `source/bin/setup.sh` and `source/bin/test_server.sh` alone.

## Files to Change

- `dockerfiles/oak/Dockerfile` — remove the two lines.
