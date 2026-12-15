# JOURNAL DU PROJET - SITE WEB DE LA COMMUNE DE ZIO 1

> **Mot-clé de reprise : « Site web Zio1 »**
> Quand l'utilisateur écrit « Site web Zio1 » (ou parle du site de la commune), lire ce journal
> et poursuivre le travail à partir de la section « PROCHAINE ÉTAPE ».
> Ce journal est la mémoire du projet : il est mis à jour à la fin de chaque séance.
> Dernière mise à jour : 15 décembre 2026.

---

## 1. CONTEXTE

- Commune de **Zio 1** (Togo, Région Maritime, chef-lieu Tsévié). Site institutionnel en français.
- Le dossier du projet : `C:\Users\BELIEVE ADZRAH\Documents\Site_Zio1_maquette`
- Site en ligne (provisoire) : **https://believeakm.github.io/site-zio1/**
- Dépôt GitHub : `BelieveAkm/site-zio1` (compte GitHub : BelieveAkm)
- Publication du site statique : double-clic sur `publier.bat` (ou `publier.ps1`).
- Identifiants et mots de passe : voir `admin\README-ADMIN.txt`, `admin\README-WORDPRESS.txt`
  et `admin\config.json` (fichiers locaux ; ne jamais les mettre dans le journal).

## 2. ÉTAT ACTUEL DES LIVRABLES

### A. Site statique (en ligne)
- 14 pages HTML : accueil, histoire, état civil, actes, développement, PDC, investir,
  actualités, médias, bureau du citoyen, contact, mentions légales, données personnelles, 404.
- Design à l'identité de la commune : vert #007040, or #FFC000, rouge #D00030,
  polices locales (Red Hat Display + Source Sans 3).
- Rubriques : jumelage Tsévié–Parthenay dans Développement (« Jumelage entre collectivités »,
  bloc dépliable, texte officiel fourni par la mairie).
- Tarifs officiels 2026 intégrés (délibération n° 009/2026 du 29 avril 2026) :
  état civil et actes administratifs.
- Slogan d'accueil : « Zio 1, une commune unie et solidaire ; un développement durable. »
- Galerie de 4 photos de cérémonies traditionnelles dans la section Origines
  (source : bureau, dossier « IMAGES HISTOIRE »).
- Améliorations d'audit déjà faites : accessibilité (hiérarchie des titres, ARIA, panneaux des
  cantons), polices hébergées localement, Open Graph, robots.txt, sitemap.xml, page 404,
  JSON-LD, mentions légales + données personnelles, consentement dans les formulaires,
  images recompressées, sommaire de page, bouton « Haut de page », bouton pause du diaporama.
- Menu principal agrandi (17 px) et corrigé pour tenir sur une ligne ; « Bureau du citoyen »
  est le bouton vert CTA à l'extrémité droite du menu.

### B. Panneau d'administration local (pour le site statique)
- Dossier `admin\` : serveur PowerShell local sur http://localhost:8090
  (double-clic sur `admin\lancer-admin.bat`).
- Fonctions : connexion administrateur, éditeur de pages avec aperçu, ajout d'actualités
  (avec image), création de pages, publication en un clic.
- `admin\config.json` (identifiants) et `admin\backups\` sont exclus de la publication Git.

### C. WordPress local (conception / gestion de contenu)
- XAMPP 8.2 installé (Apache, PHP 8.2, MariaDB) + WordPress 7.2 en français.
- Adresse : http://localhost/wordpress/ - administration : /wp-admin/
- Raccourci bureau : « WordPress Zio 1 » (lance les serveurs et ouvre l'administration).
- Thème sur mesure « Zio 1 » : identité du site (couleurs, polices, en-tête, pied de page,
  gabarits). Code sauvegardé dans `admin\wp-theme-zio1\`.
- 13 pages du site importées dans WordPress.
- Extensions : Yoast SEO, UpdraftPlus (sauvegardes), WPForms Lite (formulaires).
- Formulaire de contact natif du thème : shortcode `[zio1_contact_form]` (nonce + anti-robots).

## 3. DÉCISIONS ET PRÉFÉRENCES DE L'UTILISATEUR

- Répondre en français, de façon simple et directe.
- L'utilisateur n'est pas développeur : éviter le jargon, expliquer, vérifier avant d'annoncer.
- L'utilisateur a demandé de **revenir en arrière** sur : l'isolation d'une seule sous-rubrique
  par page, et la restructuration du site en 19 pages dédiées. Le site est revenu à cet état
  précédent. Ne pas refaire ces changements sans accord explicite.
- Les modifications doivent être vérifiées (mesures dans le navigateur) et sauvegardées.
- Le navigateur du poste : Microsoft Edge. Outils disponibles : Git, GitHub CLI, XAMPP,
  WordPress, WP-CLI. Pas de Node.js ni de Python installés.

## 4. CHRONOLOGIE RÉSUMÉE

1. Construction de la maquette du site (11 pages) à partir des documents de la mairie.
2. Intégration du texte du jumelage Tsévié–Parthenay.
3. Mise en ligne gratuite sur GitHub Pages + création du dépôt et des scripts de publication.
4. Audit complet (technique + éditorial) puis corrections : accessibilité, polices locales,
   cadre légal, partage, performances, sommaire et « Haut de page ».
5. Tentatives d'organisation des sous-rubriques (isolation, 19 pages) : **annulées** à la demande.
6. Tarifs officiels 2026 extraits du PDF scanné « Taxes et redevances Zio1 2026 » (OCR) et intégrés.
7. Panneau d'administration local livré et testé.
8. XAMPP + WordPress + thème Zio 1 + import des contenus + extensions.
9. Agrandissement du menu, correction du retour à la ligne du menu (bouton CTA), nouveau slogan,
   photos dans Origines.
10. Réorganisation des photos d'illustration : la procession et la cérémonie des pots en
   flammes passent en tête du récit des origines (site statique et WordPress).

## 5. PROCHAINE ÉTAPE

- En attente : relecture par la mairie des contenus (tarifs, chiffres, fiches projets fictives,
  « Mot du Maire », bandeaux « Maquette »), et éventuellement un nom de domaine officiel.
- Disponible à la demande : mettre WordPress en ligne (hébergement PHP/MySQL), améliorer le thème
  WordPress, créer de nouvelles pages, ajouter des actualités, etc.
- **Point de vigilance** : `admin\README-WORDPRESS.txt` contient des mots de passe et est publié
  dans le dépôt public - à déplacer hors du dépôt si l'utilisateur le souhaite.

---
*Fin du journal. Pour reprendre : « Site web Zio1 ».*
