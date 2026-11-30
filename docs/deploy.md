# Deployment

The site is served at **https://nst.art.br** from the AWS K3s cluster.

- Application code (this repository): React + Vite, built into an Nginx image.
- Kubernetes manifests: [`A1exsandro/cloud-native-lab`](https://github.com/A1exsandro/cloud-native-lab), in `platform/kubernetes/base/portfolio3d` and `platform/kubernetes/overlays/aws/portfolio3d`.
- Image registry: `registry.nst.art.br/portfolio3d:<version>`.

Deployments are manual.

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

## Release a New Version

1. Merge the release into `main` and make sure the working tree is clean:

   ```bash
   git switch main
   git pull --ff-only
   git status --short   # must be empty
   ```

2. Set the version in `package.json` (for example `0.2.0`) through a normal PR, then build with the commit as a label:

   ```bash
   VERSION=0.2.0
   docker build \
     --label org.opencontainers.image.version=$VERSION \
     --label org.opencontainers.image.revision=$(git rev-parse HEAD) \
     -t registry.nst.art.br/portfolio3d:$VERSION .
   ```

3. Test the image locally as non-root:

   ```bash
   docker run --rm -p 3091:80 --user 101 --cap-drop ALL --read-only --tmpfs /tmp \
     registry.nst.art.br/portfolio3d:$VERSION
   ```

4. Push it. Log in once with your existing registry credentials; never put them in files or docs:

   ```bash
   docker login registry.nst.art.br
   docker push registry.nst.art.br/portfolio3d:$VERSION
   ```

   Never overwrite a tag that is running in the cluster; publish a new version instead.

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
