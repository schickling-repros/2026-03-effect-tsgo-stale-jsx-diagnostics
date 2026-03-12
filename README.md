# Effect-TS/tsgo - stale JSX diagnostics after upgrading the binary

After upgrading from a pre-fix `tsgo` build to the `#11` build, the old JSX intrinsic-element errors remain until the project is rebuilt with `--force`.

## Reproduction

```bash
pnpm install
pnpm run repro
```

This requires `nix`, because the script builds two pinned `Effect-TS/tsgo` revisions.

## Expected

After the fixed `tsgo` binary is used, the project should rebuild cleanly without requiring `--force`.

## Actual

The old binary writes a failing `dist/tsconfig.tsbuildinfo`.
The fixed binary still reports the old `box` / `text` / `b` JSX errors until `--force` is used.

## Versions

- Effect-TS/tsgo (broken): `bd1258197942f077785183d8246ad9429a6902ea`
- Effect-TS/tsgo (fixed JSX guard from PR #11): `b5d333304d4e47d8530195aa439620e713228aeb`
- pnpm: `10.28.0`
- OS: Linux

## Related Issue

https://github.com/Effect-TS/tsgo/issues/14
