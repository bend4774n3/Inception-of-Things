# Inception of Things – P2

## Summary

P2 introduces Kubernetes application deployment using **K3s**, **Vagrant**, and **Ingress**. It deploys three web applications and exposes them through hostname-based routing.

## Network

| Node | IP Address |
|---|---|
| Server (`zbendahhs`) | `192.168.56.110` |

## Applications

| Application | Hostname |
|---|---|
| App 1 | `app1.com` |
| App 2 | `app2.com` |
| App 3 | Default route |

## How to Run

Start the project:

```bash
make up
```

## Available Commands

To display all available commands and their descriptions:

```bash
make help
```