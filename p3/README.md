# Inception of Things – P3

## Summary

P3 introduces GitOps using **K3d**, **Docker**, and **Argo CD**. It runs a Kubernetes cluster directly on the host machine and automatically synchronizes application deployments from a GitHub repository.

## Namespaces

| Namespace | Description |
|---|---|
| `argocd` | Argo CD components |
| `dev` | Application deployment |

## Applications

| Application | Address |
|---|---|
| Argo CD | `https://localhost:8080` |
| Playground | `http://localhost:8888` |

## How to Run

Install the required dependencies:

```bash
make install
```

Start the project:

```bash
make up
```

## Available Commands

To display all available commands and their descriptions:

```bash
make help
```
