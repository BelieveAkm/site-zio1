PANNEAU D'ADMINISTRATION DU SITE - COMMUNE DE ZIO 1
===================================================

1. DÉMARRER
   Double-cliquez sur lancer-admin.bat.
   Une fenêtre noire s'ouvre (le serveur) et votre navigateur affiche
   http://localhost:8090/
   Connectez-vous avec l'identifiant et le mot de passe fournis.
   Pour arrêter : fermez la fenêtre noire.

2. QUE PEUT-ON FAIRE ?
   - Tableau de bord : liste des pages, bouton pour modifier chacune.
   - Éditeur : modifier le code d'une page avec un aperçu en direct
     à droite. L'aperçu n'est pas enregistré tant que l'on n'a pas
     cliqué sur « Enregistrer ».
   - + Actualité : ajouter une actualité (titre, date, texte, image)
     en tête de la page Actualités.
   - + Nouvelle page : créer une page (adresse, titre, contenu) et la
     relier automatiquement au pied de page du site.
   - Publier : envoyer toutes les modifications sur GitHub. Le site en
     ligne est mis à jour en une à deux minutes.

3. SÉCURITÉ
   - Le panneau n'écoute que sur votre ordinateur (localhost) :
     personne d'autre ne peut s'y connecter depuis Internet.
   - config.json contient les identifiants : il ne doit pas être
     partagé ni publié (il est exclu de la publication Git).
   - Changez le mot de passe depuis « Mon compte » dès la première
     connexion.
   - Mot de passe oublié : dans une fenêtre PowerShell, exécutez :
       powershell -ExecutionPolicy Bypass -File serveur-admin.ps1 -ResetAdmin
     Un nouveau mot de passe sera affiché et enregistré.

4. ADMINISTRATION EN LIGNE (sans le panneau local)
   Le site est hébergé sur GitHub. Depuis un navigateur, connectez-vous
   sur https://github.com/BelieveAkm/site-zio1 : vous pouvez modifier
   un fichier directement (bouton crayon), puis « Commit changes ».
   GitHub Pages republie le site automatiquement. C'est l'équivalent
   d'un accès administrateur en ligne, mais réservé aux personnes qui
   connaissent le HTML.

5. NOTES TECHNIQUES
   - Le serveur : serveur-admin.ps1 (PowerShell, Windows uniquement).
   - Sauvegardes automatiques : dossier backups/ (avant chaque
     modification d'un fichier).
   - Le site est un site statique : il n'y a pas de base de données.
     Si un vrai système de gestion de contenu devenait nécessaire
     (WordPress, Decap CMS...), il faudrait un hébergement avec PHP
     ou un service d'authentification externe.
