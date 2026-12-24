# hello_api_config

What runs on the cluster for [hello_api](https://github.com/kunwarsgujral/hello_api).
Argo CD watches this repo and makes the cluster match it.

    hello_api CI    -> commits the new image tag to values-dev.yaml -> dev
    promote (here)  -> copies the tag from dev to stage, then stage to prod

| Path | Purpose |
|---|---|
| `argocd/root.yaml` | App of apps, the only file applied by hand |
| `argocd/apps/` | One Argo CD Application per environment |
| `chart/hello-api/` | Helm chart, shared defaults and one `values-<env>.yaml` per environment |
| `.github/workflows/validate.yaml` | Lints and renders the chart |
| `.github/workflows/promote.yaml` | Promotes to stage or prod |

## Environments

| Env | Namespace | Port | Replicas | Updated by |
|---|---|---|---|---|
| dev | `hello-api-dev` | 30081 | 1 | every push to `main` in hello_api |
| stage | `hello-api-stage` | 30082 | 1 | `promote` workflow, target `stage` |
| prod | `hello-api-prod` | 30080 | 2 | `promote` workflow, target `prod` |

## Setup

Install Argo CD, then apply the root app, where kubectl reaches the cluster:

    kubectl create namespace argocd
    kubectl apply --server-side -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/install.yaml
    kubectl -n argocd rollout status deploy/argocd-server --timeout=5m
    kubectl apply -f https://raw.githubusercontent.com/kunwarsgujral/hello_api_config/main/argocd/root.yaml
    kubectl -n argocd get applications

CI in hello_api writes here with a deploy key: the public half is a deploy key
with write access on this repo, the private half is the `CONFIG_DEPLOY_KEY`
Actions secret in hello_api.

## Everyday use

To promote, open Actions > promote > Run workflow and pick `stage`, then `prod`
once stage looks good. To roll back, `git revert` the environment's latest
`deploy(<env>):` commit.

Edits to `values.yaml` or the chart templates reach all environments at once.
Put a setting in `values-<env>.yaml` to change one environment only.

Deleting a file from `argocd/apps/` stops Argo CD managing that environment but
leaves its workloads running. Delete the namespace as well to remove them.
