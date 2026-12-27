<p align="center">
   <img src="./front/src/favicon.png" width="192px" />
</p>

# MicroCRM (P7 - Développeur Full-Stack - Java et Angular - Mettez en œuvre l'intégration et le déploiement continu d'une application Full-Stack)

MicroCRM est une application de démonstration basique ayant pour être objectif de servir de socle pour le module "P7 - Développeur Full-Stack".

L'application MicroCRM est une implémentation simplifiée d'un ["CRM" (Customer Relationship Management)](https://fr.wikipedia.org/wiki/Gestion_de_la_relation_client). Les fonctionnalités sont limitées à la création, édition et la visualisations des individus liés à des organisations.

![Page d'accueil](./misc/screenshots/screenshot_1.png)
![Édition de la fiche d'un individu](./misc/screenshots/screenshot_2.png)

## Code source

### Organisation

Ce [monorepo](https://en.wikipedia.org/wiki/Monorepo) contient les 2 composantes du projet "MicroCRM":

- La partie serveur (ou "backend"), en Java SpringBoot 3;
- La partie cliente (ou "frontend"), en Angular 17.

### Démarrer avec les sources

#### Serveur

##### Dépendances

- [OpenJDK >= 17](https://openjdk.org/)

##### Procédure

1. Se positionner dans le répertoire `back` avec une invite de commande:

   ```shell
   cd back
   ```

2. Construire le JAR:

   ```shell
   # Sur Linux
   ./gradlew build

   # Sur Windows
   gradlew.bat build
   ```

3. Démarrer le service:

   ```shell
   java -jar build/libs/microcrm.jar
   ```

Puis ouvrir l'URL http://localhost:8080 dans votre navigateur.

#### Client

##### Dépendances

- [NPM >= 10.2.4](https://www.npmjs.com/)

##### Procédure

1. Se positionner dans le répertoire `front` avec une invite de commande:

   ```shell
   cd front
   ```

2. (La première fois seulement) Installer les dépendances NodeJS:

   ```shell
   npm install
   ```

3. Démarrer le service de développement:

   ```shell
   npx @angular/cli serve
   ```

Puis ouvrir l'URL http://localhost:4200 dans votre navigateur.

### Exécution des tests

#### Client

**Dépendances**

- Google Chrome ou Chromium

Dans votre terminal:

```shell
cd front
CHROME_BIN=</path/to/google/chrome> npm test
```

#### Serveur

Dans votre terminal:

```shell
cd back
./gradlew test
```

### Images Docker

#### Client

##### Construire l'image

```shell
docker build --target front -t orion-microcrm-front:latest .
```

##### Exécuter l'image

```shell
docker run -it --rm -p 80:80 -p 443:443 orion-microcrm-front:latest
```

L'application sera disponible sur https://localhost.

#### Serveur

##### Construire l'image

```shell
docker build --target back -t orion-microcrm-back:latest .
```

##### Exécuter l'image

```shell
docker run -it --rm -p 8080:8080 orion-microcrm-back:latest
```

L'API sera disponible sur http://localhost:8080.

#### Application complète

```shell
docker compose up -d --wait --build
```

La commande construit les images, puis rend la main quand le front et le back répondent. L'application sera disponible sur https://localhost et l'API sur http://localhost:8080.

Pour l'arrêter :

```shell
docker compose down
```

## Déploiement

À chaque push sur `main`, après une CI verte, le workflow `.github/workflows/ci.yml` publie les images `back` et `front` sur GitHub Container Registry (GHCR) sous le SHA du commit, les lance ensemble pour un test de fumée, puis leur pose le tag `latest`. Les images sont publiques.

Pour lancer le dernier couple validé, sans rien construire :

```shell
docker compose up -d --wait --pull always --no-build
```

Pour une version précise, mettre d'abord le SHA complet de son commit dans la variable `TAG`.

Si GHCR refuse un envoi (`denied`), relancer les jobs en échec (*Re-run failed jobs*), seulement pour le dernier run de `main` : un run plus ancien ramènerait `latest` en arrière.

## Monitoring

Une stack ELK (Elasticsearch, Logstash et Kibana) rassemble les logs du back, de l'API et du front dans un tableau de bord. Elle se lance à la main, à part de l'application et de la CI/CD, et demande environ 4 Go de mémoire libre.

### Premier lancement

1. Créer les mots de passe. Sous Windows, ouvrir d'abord Git Bash :

   ```shell
   mkdir -p secrets
   for name in elastic_password kibana_password logstash_password editor_password kibana_encryption_key; do
     openssl rand -hex 16 > "secrets/$name.txt"
   done
   cp .env.example .env
   ```

2. Dans `.env`, choisir un nom de compte pour Kibana (`EDITOR_USERNAME`), en lettres et chiffres.

3. Lancer l'application, qui crée les volumes de logs, puis la stack ELK :

   ```shell
   docker compose up -d --wait --build
   docker compose -f docker-compose-elk.yml up -d --wait
   ```

4. Se connecter à http://localhost:5601 avec ce compte et le mot de passe écrit dans `secrets/editor_password.txt`.

5. Dans [les objets enregistrés de Kibana](http://localhost:5601/app/management/kibana/objects), importer `elk/kibana/dashboard.ndjson` avec les options par défaut.

Le tableau de bord s'appelle `MicroCRM monitoring`. Choisir la période du jour pour voir tous les logs depuis minuit.

### Lancements suivants

Les mots de passe et le tableau de bord sont conservés. Pour relancer la stack ELK :

```shell
docker compose -f docker-compose-elk.yml up -d --wait
```

Pour l'arrêter :

```shell
docker compose -f docker-compose-elk.yml down
```

Avec `-v`, la commande efface aussi le tableau de bord, à importer de nouveau.