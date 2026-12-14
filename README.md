# Portfolio 3D

> Interactive 3D developer portfolio built with React and Three.js, self-hosted on Kubernetes.

**Live:** [nst.art.br](https://nst.art.br)

![React](https://img.shields.io/badge/React-18-61DAFB?logo=react&logoColor=black)
![Three.js](https://img.shields.io/badge/Three.js-React%20Three%20Fiber-000000?logo=threedotjs)
![Vite](https://img.shields.io/badge/Vite-4-646CFF?logo=vite&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind%20CSS-3-06B6D4?logo=tailwindcss&logoColor=white)
![Kubernetes](https://img.shields.io/badge/deployed%20on-Kubernetes-326CE5?logo=kubernetes&logoColor=white)

![Home page with the 3D desktop scene](docs/images/home.png)

---

## Features

- **3D scenes** rendered with React Three Fiber and drei: a desktop computer model in the hero, a star field background and technology balls.
- **Animations** with Framer Motion as sections scroll into view.
- **Internationalization** in English and Portuguese with i18next, switched by flag in the navigation bar.
- **Responsive layout** with Tailwind CSS; the 3D model is scaled down and the 3D technology section is skipped on mobile.
- **WebGL fallback:** an error boundary keeps the page usable when the browser cannot create a WebGL context.

## Tech Stack

| Area | Technologies |
|---|---|
| UI | React 18, React Router, Tailwind CSS, Framer Motion |
| 3D | Three.js, @react-three/fiber, @react-three/drei |
| i18n | i18next, react-i18next, i18next-browser-languagedetector |
| Build | Vite, ESLint |
| Runtime | Nginx (non-root), Docker, Kubernetes (K3s) |

## Running Locally

Requirements: Node.js 22.

```bash
npm ci --legacy-peer-deps
npm run dev        # http://localhost:5173
npm run build      # production build in dist/
npm run lint
```

With Docker, using the same non-root settings as the cluster:

```bash
docker compose up --build   # http://localhost:3001
docker compose down
```

## Deployment

The production image is a two-stage build: Node builds the site and Nginx serves `dist` as the non-root `nginx` user (UID 101), with SPA fallback, security headers, gzip and long-term caching for static assets.

Images are published to a private registry and deployed to a K3s cluster on AWS. The Kubernetes manifests live in [cloud-native-lab](https://github.com/A1exsandro/cloud-native-lab), which also provides ingress and automatic TLS.

Step-by-step release instructions: [docs/deploy.md](docs/deploy.md).

## Project Structure

```text
src/
├── components/        # Page sections (Hero, About, Projects, Tech, Footer) and 3D canvases
│   └── i18n/          # Language selector and translations (en-US, pt-BR)
├── constants/         # Navigation, services, projects and technologies shown on the page
├── contexts/          # Mobile detection
├── hoc/               # Section wrapper with scroll animations
└── utils/             # Framer Motion variants
public/                # 3D models and static files
```

## Acknowledgements

The initial layout and 3D scenes were based on the [JavaScript Mastery](https://www.youtube.com/@javascriptmastery) 3D portfolio tutorial. This repository extends it with internationalization, a WebGL fallback, a hardened container image and a Kubernetes deployment.
