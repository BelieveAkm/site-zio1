WORDPRESS LOCAL - COMMUNE DE ZIO 1
==================================

INSTALLATION
  XAMPP 8.2 (Apache, PHP 8.2, MariaDB 10.4) + WordPress 7.2 en français.
  Site                : http://localhost/wordpress/
  Administration      : http://localhost/wordpress/wp-admin/
    Identifiant       : admin
    Mot de passe      : Zio1-WordPress-2026!
  Base de données     : zio_wp  (utilisateur zio_wp / mot de passe Zp7-Vq2m-Kx9-Lr4)
  phpMyAdmin          : http://localhost/phpmyadmin
  Dossier WordPress   : C:\xampp\htdocs\wordpress

DÉMARRER
  Double-cliquez sur le raccourci « WordPress Zio 1 » du bureau (ou sur
  C:\xampp\demarrer-wordpress.bat). Il lance MariaDB et Apache s'ils ne
  tournent pas, puis ouvre l'administration.

THÈME « Zio 1 »
  Emplacement : wp-content/themes/zio1
  - Reprend l'identité du site statique : couleurs vert/or/rouge, polices
    locales, en-tête, pied de page, cartes, boutons.
  - Gabarits : front-page, page, single, index, 404, header/footer.
  - Menu principal : Apparence > Menus.
  - Formulaire de contact natif : shortcode [zio1_contact_form]
    (envoi par e-mail, piège à robots et jeton de sécurité nonce).

CONTENU IMPORTÉ
  Les 13 pages du site statique sont dans WordPress (Accueil, La commune,
  Démarches, Actes administratifs, Développement, PDC 2023-2027, Investir,
  Médias, Actualités, Bureau du citoyen, Contact, Mentions légales,
  Données personnelles). Les images pointent vers le dossier du thème.

EXTENSIONS INSTALLÉES
  - Yoast SEO       : référencement
  - UpdraftPlus     : sauvegardes (à configurer dans Réglages > UpdraftPlus)
  - WPForms Lite    : formulaires (le formulaire du site est natif au thème)

HÉBERGEMENT EN LIGNE
  WordPress ne peut pas être hébergé sur GitHub Pages (pas de PHP/MySQL).
  Le site en ligne reste pour l'instant le site statique :
  https://believeakm.github.io/site-zio1/
  Pour mettre WordPress en ligne : louer un hébergement PHP/MySQL, puis
  migrer (UpdraftPlus ou Outils > Exportation).

SAUVEGARDE DU CODE DU THÈME
  Une copie des fichiers du thème (PHP/CSS) est conservée dans le dépôt du
  site : admin\wp-theme-zio1\.
