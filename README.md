# Adminer Helm chart

This chart deploys the official [Adminer](https://www.adminer.org/) container as
a Kubernetes `Deployment` and `ClusterIP` `Service`. It supports Kubernetes
Ingress and Gateway API `HTTPRoute`.

## Install

```sh
helm install adminer ./ -n adminer --create-namespace
```

Adminer is not exposed outside the cluster by default. Enable either an Ingress
or an HTTPRoute in your release values.

## Ingress

```yaml
ingress:
  enabled: true
  className: nginx
  hosts:
    - host: adminer.example.com
      paths:
        - path: /
          pathType: Prefix
  tls:
    - hosts:
        - adminer.example.com
      secretName: adminer-tls
```

The TLS Secret is managed by your ingress controller or certificate tooling;
the chart does not create it.

## Gateway API HTTPRoute

The cluster must have the Gateway API CRDs and a Gateway controller installed.

```yaml
httpRoute:
  enabled: true
  parentRefs:
    - name: public-gateway
      namespace: gateway-system
  hostnames:
    - adminer.example.com
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /
```

The chart creates an `HTTPRoute` using `gateway.networking.k8s.io/v1`. The
backend Service reference is managed by the chart; route matches and filters
can be configured in `httpRoute.rules`.

## Secrets

The chart never creates a Kubernetes Secret and has no password or secret-value
fields in `values.yaml`. Adminer normally prompts for database credentials in
its UI; do not put database passwords in Helm values.

To provide sensitive environment variables, create a Secret outside this chart
(manually or with External Secrets Operator) and set only its name:

```yaml
existingSecret: adminer-env
```

The Secret's keys are exposed to the container as environment variables.
External Secrets Operator can manage that Secret independently; configure its
`ExternalSecret` to write the name provided in `existingSecret`. The chart
does not install or manage the operator or its custom resources.

## Configuration

Selected non-secret options:

| Value | Default | Description |
| --- | --- | --- |
| `image.repository` | `adminer` | Official Adminer container image |
| `image.tag` | `5.5.1` | Image tag |
| `replicaCount` | `1` | Number of replicas |
| `adminer.defaultServer` | `""` | Initial database server (`ADMINER_DEFAULT_SERVER`) |
| `adminer.design` | `""` | Adminer design (`ADMINER_DESIGN`) |
| `adminer.plugins` | `""` | Comma-separated plugins (`ADMINER_PLUGINS`) |
| `service.port` | `8080` | ClusterIP Service port |
| `existingSecret` | `""` | Existing Secret name to expose as environment variables |
| `ingress.enabled` | `false` | Create a Kubernetes Ingress |
| `httpRoute.enabled` | `false` | Create a Gateway API HTTPRoute |

Both routing resources can be enabled when needed. For a typical installation,
enable only the one used by your cluster.

## CI and releases

GitHub Actions runs `helm lint` and renders the default chart, Ingress,
HTTPRoute, and existing-Secret configurations for pull requests and pushes to
`main`.

Merging Conventional Commits into `main` triggers semantic-release:

- `fix:` creates a patch release.
- `feat:` creates a minor release.
- A `BREAKING CHANGE:` footer creates a major release.

The release workflow updates `Chart.yaml`, publishes a GitHub Release with the
packaged chart attached, and pushes the OCI chart to
`oci://ghcr.io/<owner>/charts/adminer`. It uses the automatically provided
`GITHUB_TOKEN`; no personal access token or secret value is stored in the
repository. Ensure the workflow is allowed to write repository contents and
packages. Configure the GHCR package's visibility if consumers need to pull it
without authentication.
