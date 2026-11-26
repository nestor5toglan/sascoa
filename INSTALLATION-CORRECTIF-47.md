# SASCOA correction du sélecteur et gestion des bannières

À appliquer APRÈS le correctif retours client déjà installé. La migration 27 et l’import des 32 domaines restent en place : ne pas les rejouer.

## Corrections

- Domaines et Catégories devient un champ compact dans la même ligne que la recherche de l’annuaire et le bouton Rechercher.
- Le menu s’ouvre au clic sur le champ. Survol d’un domaine ou d’une catégorie : ouverture du niveau suivant. Clic sur le nom : sélection. Les flèches permettent l’exploration tactile sans sélectionner. Clic en dehors, Échap, changement de focus hors du menu et défilement de la page : fermeture. Le défilement à l’intérieur du menu ne le ferme pas.
- Le menu est rendu hors de la grille du formulaire pour éviter le rognage. Il est limité à la largeur et à la hauteur de la fenêtre ; les niveaux très profonds restent accessibles par défilement horizontal.
- Dans Souscrire à l’annuaire, le champ est sur toute la largeur du formulaire. La grande illustration décorative sous les coordonnées n’est plus affichée sur cette page et les colonnes sont alignées en haut.
- La présentation éditoriale publiée du SASCOA est remplacée sur l’accueil par un grand bouton Présentation du SASCOA. Il ouvre le texte dans une modale refermable, avec police de 16 px. Le texte se modifie toujours dans Administration → Présentation SASCOA.
- Les publicités ont une image de fond, en haut et en bas de chaque page publique, plus l’emplacement sous la recherche de l’annuaire. Une image graphique SASCOA locale sert de fond tant qu’aucune campagne n’est configurée. Cette image est un emplacement disponible, pas une publicité client fictive.
- Un nouvel écran Administration → Bannières publicitaires permet de téléverser l’image, saisir le titre et le lien, choisir la page et l’emplacement, activer/désactiver, programmer le début et la fin en UTC et supprimer la configuration.
- Une bannière spécifique à une page remplace celle de Toutes les pages pour le même emplacement. Une seule configuration par paire page/emplacement ; modifier l’existante pour changer la création. Les campagnes désactivées, futures ou expirées ne sont pas proposées au visiteur.
- Les images restent dans le bucket privé sascoa-media, sous ads/. Seules les images d’une campagne actuellement publiée sont autorisées en lecture publique ; aucune nouvelle permission n’est donnée au bucket sascoa-private. Les administrateurs actifs root/director peuvent gérer les campagnes. La suppression de configuration conserve le fichier pour éviter de supprimer une image encore utilisée ailleurs.

## Installation

1. Extraire ce ZIP hors du projet et copier uniquement sascoa-correctif-47.patch à la racine du projet.

~~~powershell
cd "C:\Users\VIRUS ITEM9\Desktop\sascoa"
git apply --check .\sascoa-correctif-47.patch
~~~

2. Si aucun message d’erreur :

~~~powershell
git apply --index .\sascoa-correctif-47.patch
cd frontend
npm.cmd run test:unit -- --run --no-file-parallelism
npm.cmd run build
~~~

Le correctif crée lui-même les fichiers nécessaires, dont le SQL. Les copies des fichiers individuels fournies dans ce ZIP sont pour consultation ; ne pas les recopier par-dessus le projet en plus du patch.

3. Dans Supabase SQL Editor du projet SASCOA, exécuter une seule fois le contenu de :

supabase/migrations/202611260028_advertising_banners.sql

Ne pas rejouer la migration 27 ni le seed des domaines. Les fonctions Edge existantes ne changent pas.

4. Lancer npm.cmd run dev puis vérifier les deux pages Annuaire et Souscrire à l’annuaire sur ordinateur et mobile :
   - champ fermé sur la même ligne que la recherche sur grand écran ;
   - ouverture des catégories au survol ; clic extérieur et Échap referment le menu ;
   - sélection d’un enfant et envoi du formulaire ;
   - bouton de présentation et fermeture de la modale ;
   - gestion des bannières dans /administration/publicites.

5. Créer une bannière de test dans le backoffice. Choisir la page Annuaire, l’emplacement sous la recherche et une image JPEG/PNG/WebP de 2 Mo maximum. Taille recommandée : 1600 × 320 px, texte important au centre pour résister au recadrage mobile. Enregistrer puis vérifier l’image de fond sur l’annuaire. Une bannière par emplacement peut avoir sa propre image, indépendamment des autres.

6. Une fois les contrôles locaux réussis, publier selon le flux habituel :

~~~powershell
cd "C:\Users\VIRUS ITEM9\Desktop\sascoa"
git diff --cached --stat
git commit -m "fix: corriger les filtres et gerer les bannieres SASCOA"
git push origin main
~~~

Si le lot précédent n’a pas encore été commité, ce commit peut regrouper les deux lots déjà présents dans l’index. Ne pas utiliser git add . : les patches locaux ne font pas partie du site.

## Vérifications

Compilation TypeScript et production réussies. Tests de composants : fermeture extérieure, survol, sélection, formulaire de souscription, modale de présentation et métadonnées. Les tests publicitaires contrôlent la priorité par page, la validation et les conflits de version.

Les 28 migrations ont été exécutées sur PostgreSQL embarqué avec un schéma Auth/Storage minimal de test. Les tests SQL vérifient qu’un admin est autorisé, qu’un non-admin ne peut pas créer de campagne et que les campagnes futures/désactivées et leurs images ne sont pas lisibles par un visiteur.

Aucun changement n’a été appliqué à votre Supabase ni au site publié pendant cette préparation. Le navigateur distant n’accède pas à l’aperçu local ; le contrôle visuel final est donc à effectuer dans votre navigateur avant publication.
