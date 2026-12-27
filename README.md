![Terraform](https://img.shields.io/badge/Terraform-844FBA?logo=terraform&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?logo=githubactions&logoColor=white)
![Caddy](https://img.shields.io/badge/Caddy-1F88C0?logo=caddy&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)
![Hetzner](https://img.shields.io/badge/Hetzner-D50C2D?logo=hetzner&logoColor=white)
<br>![CI](https://github.com/louisdumon/urlshortener/actions/workflows/deploy.yml/badge.svg)
![CD](https://github.com/louisdumon/urlshortener-infra/actions/workflows/deploy.yml/badge.svg)

---
<br>

**Raccourcisseur d'URL déployé automatiquement sur un serveur Hetzner pour m'initier au DevOps**
<br><br>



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

### J'ai appris à:
- Décrire une infra avec Terraform
- Créer un pipeline CI/CD via Github Actions

### Structure du projet:

- [urlshortener](https://github.com/louisdumon/urlshortener): Backend volontairement simple en `python` `fastapi` qui sert de raccourcisseur d'url.
- [urlshortener-infra](https://github.com/louisdumon/urlshortener-infra): Dossier qui contient le dockercompose, les secrets sont générés avec `Make` en local et injectés par `Terraform` sur le serveur. J'utilise `postgres`, `caddy`, `adminer`, et l'image de mon app hébergée sur `GHCR` (Github Container Registry)
- [urlshortener-terraform](https://github.com/louisdumon/urlshortener-terraform): Dossier contenant le `main.tf` et le `init.sh` pour le serveur.

### Provisioning

Un `terraform apply`:
- Crée un volume et un serveur chez Hetzner
- Enregistre des configurations DNS sur les sous-domaines `short.` et `panel.` du nom de domaine configuré chez Gandi pointant vers l'ip du serveur Hetzner
- Ajoute l'ip du serveur dans les variables Github Actions de `urlshortener-infra`: `DEPLOY_HOST`
- Ajoute une clé ssh privée dans les secrets du repo `urlshortener-infra`: `DEPLOY_SSH_KEY` et sa publique dans les `~/.ssh/authorized_keys` du serveur

### CI/CD:

Une mise à jour sur `urlshortener`:
- Lance des tests, build une image docker et l'envoie sur GHCR
- Met à jour le SHA renseigné dans `urlshortener-infra`.
- (Du git push à la mise en ligne: ~1 minute)

<img src="docs/ci_shortener.png" alt="CI réussie" width="200">

Une mise à jour sur `urlshortener-infra`:
- Crée un runner qui se connecte à l'ip `DEPLOY_HOST` via la clé `DEPLOY_SSH_KEY` et lance `deploy.sh` pour mettre à jour la version sur le serveur.

<img src="docs/cd_infra.png" alt="CD réussie" width="200">

### Mes choix

- La clé ssh du CI est configurée pour ne pouvoir lancer que `deploy.sh` via une forced command dans `authorized_keys` sur le serveur
- Le volume est séparé pour pouvoir recréer le serveur sans perdre la db.
- Trois repos plutôt qu'un seul, l'app ne sait pas où elle est déployée, ça réduit le couplage
- `make up` fonctionne que l'app soit déployée en local, à la main sur un serveur ou via `Terraform`
- Rien n'est hardcodé: le domaine est configurable depuis le fichier `.tfvars` dans `urlshortener-terraform` et l'ip est récupérée automatiquement.
- Chaque image d'`urlshortener` est taguée avec le SHA de son commit plutôt que `latest` pour savoir quelle version est en cours d'exécution, pour que compose relance le container en cas de mise à jour et pour pouvoir faire un simple `git revert` pour rollback

### Utilisation de l'IA
J'ai utilisé Claude comme un tuteur (explications, relecture, débogage et exemples de syntaxe).
J'ai écrit chaque fichier et ai décidé de l'architecture, le schéma du `README.MD` a été généré par IA.
