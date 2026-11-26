# SASCOA mise à jour des retours client

Base de départ : commit 9ed3bdcbcf66344c87bca39f604b17dc63934660, branche main du dépôt nestor5toglan/sascoa.
Cette livraison est préparée et testée localement. Elle n’a pas été déployée et ne modifie pas les données de production pendant sa préparation.

## Ce qui change

1. L’annuaire expose des domaines, catégories et sous-catégories. Sur ordinateur, le survol d’un élément ouvre le niveau suivant en colonnes. Le clic sur un nom applique le filtre au parent et à tous ses descendants. Le bouton flèche permet d’explorer sans sélectionner sur mobile ; le focus au clavier ouvre aussi la branche, Échap replie les colonnes. Le composant utilise l’arbre vivant de la base, sans plafond de profondeur.
2. La nomenclature officielle fournit 32 domaines, 234 catégories et 12 sous-catégories explicites. Le fichier NOMENCLATURE-ANNUAIRE.md permet de contrôler les libellés. Les exemples entre parenthèses séparés par des virgules deviennent un sous-niveau. Les intitulés sans subdivision explicite restent inchangés. Les doublons dans une même branche sont retirés. Les anciens domaines et affectations des entreprises sont conservés. Leur reclassement sous les nouveaux domaines, si nécessaire, se fait dans l’admin après revue.
3. Dans Domaines et Catégories, le parent est modifiable ; le bouton Ajouter une sous-catégorie préremplit le parent. La base autorise un même nom dans plusieurs branches distinctes mais refuse deux frères homonymes et les cycles.
4. Tous les boutons Souscrire à l’annuaire pointent vers /souscrire-annuaire/. Le formulaire exige le nom de la structure et sa classification, avec consentement et Turnstile. Il utilise le service de contact sécurisé déjà déployé : les demandes arrivent dans Messages et souscriptions avec un filtre spécifique. Aucune publication d’entreprise et aucun paiement ne sont automatiques.
5. L’entrée À propos disparaît du header et du footer ; les anciennes URL /a-propos/ et /#/a-propos sont redirigées par l’application vers l’accueil. Le corps éditorial publié de l’ancienne page est affiché sur l’accueil. Il reste modifiable via Présentation SASCOA dans l’administration.
6. Deux emplacements publicitaires réservés sont visibles sur les pages publiques, plus un bandeau sous la recherche dans l’annuaire. La mention Publicité et le lien Annoncer sur SASCOA sont présents. Ce sont des emplacements disponibles, pas de faux annonceurs ni une régie publicitaire active. L’ajout de créations, planification et statistiques publicitaires n’est pas implémenté dans ce lot.
7. Rencontres professionnelles et Séminaires de formation sont ajoutés aux types d’événements et au sous-menu. Les entrées du menu filtrent réellement la liste. Les programmes Pitch et Hackathon s’affichent en bas de l’agenda et sur le salon seulement si la configuration de candidature est active et disponible ; sur le salon, le programme doit être lié à l’édition affichée.
8. La mention de sélection de l’édition en cours n’est plus exposée en tête de page. L’accès aux archives reste disponible. Les objectifs et impacts ont leurs propres champs éditoriaux dans la fiche événement. La médiathèque est un contenu riche avec images téléversées et liens, modifiable dans la fiche salon et affiché à la fin de sa page. Les fichiers gardent les permissions privées du bucket et ne deviennent lisibles publiquement qu’une fois référencés par un événement publié.
9. Un événement hors salon peut recevoir un nom de partenaire et l’option Annoncer cet événement dans la pop-up du salon. Les annonces publiées et non terminées sont proposées au visiteur. Une pop-up s’ouvre après neuf secondes, au plus une fois par session pour la liste d’événements courante ; elle attend si une autre modale est ouverte. Le bouton permet de la rouvrir. Les erreurs de chargement n’empêchent pas le salon de s’afficher.
10. Les libellés Consulter l’agenda et Autres événements remplacent les anciens libellés demandés. Le titre et la description SEO de l’annuaire suivent la nouvelle nomenclature. Le sitemap inclut la souscription et ne liste plus À propos.

Les dates 2025–2026, budgets et affirmations du dossier général joint à la nomenclature ne sont pas injectés sur le site.

## Installation dans l’ordre

### 1 Vérifier le correctif local

Extraire le ZIP dans un dossier distinct, puis copier uniquement sascoa-retours-client.patch à la racine du projet local.

Dans PowerShell :

~~~powershell
cd "C:\Users\VIRUS ITEM9\Desktop\sascoa"
git status --short
git apply --check .\sascoa-retours-client.patch
~~~

Si git apply --check signale un conflit, ne pas utiliser --reject ou écraser les fichiers : comparer les changements locaux au commit de départ. Aucun fichier n’est modifié par --check. Si des modifications locales existent sur les fichiers concernés, les sauvegarder avant toute intégration.

Si le contrôle ne signale aucune erreur :

~~~powershell
git apply --index .\sascoa-retours-client.patch
cd frontend
npm.cmd run test:unit -- --run
npm.cmd run build
~~~

Le patch contient les nouveaux fichiers SQL et les fichiers front. Les copies frontend/ et supabase/ dans le ZIP sont fournies pour lecture et comparaison ; ne pas cumuler copie manuelle et application du patch.

### 2 Mettre la base à jour avant de publier le front

Conserver un export de la base et des contenus avant le déploiement.

Dans Supabase SQL Editor du bon projet, exécuter une seule fois :

supabase/migrations/202611260027_client_directory_and_events.sql

Cette migration remplace seulement l’unicité globale des noms par une unicité entre frères, ajoute les nouveaux types et champs d’événements et autorise la lecture des images référencées dans ces nouveaux champs pour les événements publiés. Elle n’efface aucune table, entreprise ou candidature et ne rend aucun bucket public.

Si les migrations sont gérées par la CLI, utiliser le mécanisme de déploiement habituel, contrôler le dry-run et ne pas rejouer manuellement une migration déjà appliquée.

### 3 Importer la nomenclature

Exécuter ensuite dans SQL Editor :

supabase/seed_official_directory_46.sql

Ce script est relançable. Il réutilise les éléments portant le même nom sous le même parent et ajoute les éléments manquants. Il ne renomme ni ne déplace automatiquement les anciens classements. Il ne touche pas aux entreprises.

Contrôler :

~~~sql
select d.name as domaine, c.name as categorie, s.name as sous_categorie
from public.activity_sectors d
left join public.activity_sectors c on c.parent_id=d.id
left join public.activity_sectors s on s.parent_id=c.id
where d.parent_id is null
order by d.name,c.name,s.name;
~~~

### 4 Tester localement et renseigner l’administration

Lancer npm.cmd run dev. Vérifier au minimum :

- Annuaire : survol, exploration au toucher, sélection d’un domaine puis d’une sous-catégorie ; la sélection inclut ses descendants ; recherche et pagination.
- Administration → Domaines et Catégories : créer un enfant, choisir un autre parent, vérifier le classement d’une entreprise existante.
- Souscription : envoyer une demande de test puis la retrouver avec le filtre dédié dans Messages et souscriptions.
- Présentation SASCOA : contrôler le contenu fusionné sur l’accueil. L’ancienne page éditoriale doit être publiée pour apparaître.
- Administration → Événements → Modifier un salon : renseigner objectifs, impacts et médiathèque, enregistrer puis vérifier sur le site.
- Pour une annonce partenaire : créer ou modifier une rencontre, saisir son partenaire, cocher l’annonce et publier avec une date non terminée. Contrôler la pop-up sur le salon et son lien vers le détail de l’événement.
- Vérifier les programmes actifs : un programme lié à une autre édition ne doit pas apparaître sur l’édition courante.
- Contrôler mobile, clavier, fermeture des modales, PDF programme et absence de débordement.

Les Edge Functions existantes n’ont pas besoin d’être redéployées : leurs contrats sont conservés.

### 5 Publier après la mise à jour de la base

~~~powershell
cd "C:\Users\VIRUS ITEM9\Desktop\sascoa"
git diff --cached --stat
git commit -m "feat: structurer les domaines et appliquer les retours client SASCOA"
git push origin main
~~~

Attendre le workflow vert. Tester les nouvelles URL directement et après actualisation. Contrôler https://sascoa.com/sitemap.xml. Ne pas publier la nouvelle version front avant la migration SQL, car elle lit les nouveaux champs.

## Vérifications effectuées pour cette livraison

- Compilation TypeScript et production Vite réussies.
- 207 tests Vitest réussis, dont navigation multi-niveau, survol sans sélection, clavier/tactile, nomenclature, souscription dédiée, programmes par salon et annonce sans chevauchement d’une modale.
- Exécution des 27 migrations sur PostgreSQL embarqué de test avec un schéma Auth/Storage minimal ; import officiel relancé deux fois sans doublon ; catégorie homonyme autorisée dans deux branches ; cycle rejeté.
- La base Supabase réelle, ses données et l’envoi réel de formulaires n’ont pas été modifiés ou testés par cette préparation.
- Le contrôle visuel dans un navigateur réel reste à effectuer : le navigateur de test disponible n’a pas pu être lancé dans cet environnement. Les tests de composants et la compilation ne remplacent pas cette recette visuelle.
