# Deployment

The site is served at **https://nst.art.br** from the AWS K3s cluster.

- Application code (this repository): React + Vite, built into an Nginx image.
- Kubernetes manifests: [`A1exsandro/cloud-native-lab`](https://github.com/A1exsandro/cloud-native-lab), in `platform/kubernetes/base/portfolio3d` and `platform/kubernetes/overlays/aws/portfolio3d`.
- Image registry: `registry.nst.art.br/portfolio3d:<version>`.

Images are built, scanned and signed by GitHub Actions. Deployments are manual.

## Image

The `Dockerfile` has two stages:

1. `node:22-alpine` runs `npm ci` and `npm run build`.
2. `nginx:alpine` serves `dist` with `nginx.conf`.

`nginx.conf` replaces `/etc/nginx/nginx.conf` so the container runs as the non-root `nginx` user (UID 101): the pid file and temporary paths live in `/tmp`. It also provides the SPA fallback, security headers, gzip and long-term caching for `/assets/`.

## Local Run

```bash
docker compose up --build
# http://localhost:3001
docker compose down
```

Compose runs the container as UID 101 with all capabilities dropped, the same as the cluster.

## CI

| Workflow | When | What it does |
|---|---|---|
| [`ci.yml`](../.github/workflows/ci.yml) | Pull requests and pushes to `develop` and `main` | Builds the image (including `vite build`), runs the smoke test and scans with Trivy. Fixable CRITICAL vulnerabilities fail, HIGH are reported. Nothing is pushed. |
| [`release.yml`](../.github/workflows/release.yml) | `vX.Y.Z` tags | After approval in the `release` environment: build, smoke test, Trivy, SPDX SBOM, push as `ci-push`, cosign keyless signature and SBOM attestation ([ADR-0014](https://github.com/A1exsandro/cloud-native-lab/blob/main/docs/adr/0014-image-supply-chain.md)). |

`scripts/smoke-test.sh <image>` opens the site in headless Chrome **without WebGL** and checks that the content renders. Run it locally with any image:

```bash
docker build -t portfolio3d:local .
./scripts/smoke-test.sh portfolio3d:local
```

## Release a New Version

1. Set the version in `package.json` and `package-lock.json` through a normal PR, and merge it into `main`.
2. Tag `main` with the same version:

   ```bash
   git switch main && git pull --ff-only
   git tag -a vX.Y.Z -m "portfolio3d X.Y.Z"
   git push origin vX.Y.Z
   ```

3. Approve the `release` job on GitHub. The pipeline refuses a tag that does not match `package.json` or a version that already exists in the registry.
4. Verify the signature, using the digest from the job summary:

   ```bash
   cosign verify registry.nst.art.br/portfolio3d@sha256:<digest> \
     --certificate-identity https://github.com/A1exsandro/portfolio3d/.github/workflows/release.yml@refs/tags/vX.Y.Z \
     --certificate-oidc-issuer https://token.actions.githubusercontent.com
   ```

Images up to 0.1.1 were built by hand and are not signed.

## Deploy to the Cluster

In `cloud-native-lab`, update the image tag in `platform/kubernetes/base/portfolio3d/deployment.yaml`, then:

```bash
kubectl-aws diff -k platform/kubernetes/overlays/aws/portfolio3d
kubectl-aws apply -k platform/kubernetes/overlays/aws/portfolio3d
kubectl-aws rollout status deployment/portfolio3d -n portfolio3d
```

Always use `kubectl-aws`, never bare `kubectl`. The pull secret `registry-pull-credentials` in the `portfolio3d` namespace is created manually and is not stored in Git.

Record the deployment in the `cloud-native-lab` journal.

### Rollback

Set the previous tag in the Deployment and apply again, or:

```bash
kubectl-aws rollout undo deployment/portfolio3d -n portfolio3d
```

## Legacy

Earlier versions were published to Docker Hub as `a1exsandro/portfolio-3d-i18n`. That flow is no longer used.
