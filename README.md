**Raccourcisseur d'URL déployé automatiquement sur un serveur Hetzner pour m'initier au DevOps**

<img src="https://skillicons.dev/icons?i=terraform,docker,githubactions,python,fastapi,postgres,linux" width="294" alt="Stack">

![CI](https://github.com/louisdumon/urlshortener/actions/workflows/deploy.yml/badge.svg)
![CD](https://github.com/louisdumon/urlshortener-infra/actions/workflows/deploy.yml/badge.svg)

<img src="./docs/titles/archi.svg" width="100%" alt="Archi">

```mermaid
flowchart TB
    push([git push]) --> app[urlshortener]
    app -->|"1. teste et publie l'image"| ghcr[(GHCR)]
    app -->|"2. met à jour le SHA"| infra[urlshortener-infra]
    ghcr -.->|"4. nouvelle image"| server
    infra -->|"3. lance deploy.sh en SSH"| server
    terraform[urlshortener-terraform] ==>|"crée"| server

    subgraph server[Serveur Hetzner]
        direction LR
        caddy[Caddy] --> shortener[App] --> db[Postgres]
        caddy --> adminer[Adminer] --> db
    end

    server -->|"données Postgres"| volume[(Volume Hetzner)]
```

<img src="./docs/titles/appris.svg" width="100%" alt="Appris">

- Décrire une infra avec Terraform
- Créer un pipeline CI/CD via Github Actions

<img src="./docs/titles/structure.svg" width="100%" alt="Structure">

| Repo | Rôle |
|---|---|
| [urlshortener](https://github.com/louisdumon/urlshortener) | Backend volontairement simple en `python` `fastapi` qui sert de raccourcisseur d'url. |
| [urlshortener-infra](https://github.com/louisdumon/urlshortener-infra) | Dossier qui contient le dockercompose, les secrets sont générés avec `Make` en local et injectés par `Terraform` sur le serveur. J'utilise `postgres`, `caddy`, `adminer`, et l'image de mon app hébergée sur `GHCR` (Github Container Registry) |
| [urlshortener-terraform](https://github.com/louisdumon/urlshortener-terraform) | Dossier contenant le `main.tf` et le `init.sh` pour le serveur. |
| [urlshortener-k8s](https://github.com/louisdumon/urlshortener-k8s) | Dossier contenant les manifestes `Kubernetes` pour déployer l'app, `postgres` et `adminer` avec du stockage persistant, lancés avec `make up` / `make down`. |

<img src="./docs/titles/provisioning.svg" width="100%" alt="Provisioning">

Un `terraform apply`:
- Crée un volume et un serveur chez Hetzner
- Enregistre des configurations DNS sur les sous-domaines `short.` et `panel.` du nom de domaine configuré chez Gandi pointant vers l'ip du serveur Hetzner
- Ajoute l'ip du serveur dans les variables Github Actions de `urlshortener-infra`: `DEPLOY_HOST`
- Ajoute une clé ssh privée dans les secrets du repo `urlshortener-infra`: `DEPLOY_SSH_KEY` et sa publique dans les `~/.ssh/authorized_keys` du serveur

<img src="./docs/titles/cicd.svg" width="100%" alt="CI/CD">

Une mise à jour sur `urlshortener`:
- Lance des tests, build une image docker et l'envoie sur GHCR
- Met à jour le SHA renseigné dans `urlshortener-infra`.
- (Du git push à la mise en ligne: ~1 minute)

Une mise à jour sur `urlshortener-infra`:
- Crée un runner qui se connecte à l'ip `DEPLOY_HOST` via la clé `DEPLOY_SSH_KEY` et lance `deploy.sh` pour mettre à jour la version sur le serveur.

<details>
<summary>Voir les runs CI/CD</summary>

<img src="docs/ci_shortener.png" alt="CI réussie" width="200"> <img src="docs/cd_infra.png" alt="CD réussie" width="200">

</details>

<img src="./docs/titles/choix.svg" width="100%" alt="Choix">

- La clé ssh du CI est configurée pour ne pouvoir lancer que `deploy.sh` via une forced command dans `authorized_keys` sur le serveur
- Le volume est séparé pour pouvoir recréer le serveur sans perdre la db.
- Trois repos plutôt qu'un seul, l'app ne sait pas où elle est déployée, ça réduit le couplage
- `make up` fonctionne que l'app soit déployée en local, à la main sur un serveur ou via `Terraform`
- Rien n'est hardcodé: le domaine est configurable depuis le fichier `.tfvars` dans `urlshortener-terraform` et l'ip est récupérée automatiquement.
- Chaque image d'`urlshortener` est taguée avec le SHA de son commit plutôt que `latest` pour savoir quelle version est en cours d'exécution, pour que compose relance le container en cas de mise à jour et pour pouvoir faire un simple `git revert` pour rollback

<img src="./docs/titles/ia.svg" width="100%" alt="IA">

J'ai utilisé Claude comme un tuteur (explications, relecture, débogage et exemples de syntaxe).
J'ai écrit chaque fichier et ai décidé de l'architecture, le schéma du `README.MD` a été généré par IA.
