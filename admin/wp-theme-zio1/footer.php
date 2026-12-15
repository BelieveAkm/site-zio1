<?php
/**
 * Pied de page du site.
 *
 * @package zio1
 */
?>
  </main>

  <footer>
    <div class="container">
      <div class="foot-grid">
        <div class="foot-brand">
          <img class="foot-logo" src="<?php echo esc_url( get_template_directory_uri() . '/assets/logo-zio1.png' ); ?>" alt="Logo de la Commune de Zio 1">
          <span class="name">Commune Zio 1</span>
          <span class="sub">République Togolaise</span>
          <p>Une commune solidaire et tournée vers l'avenir, au service de ses citoyens et de son territoire.</p>
        </div>
        <div>
          <h2>Zio 1</h2>
          <ul>
            <li><a href="<?php echo esc_url( home_url( '/histoire/' ) ); ?>">Histoire</a></li>
            <li><a href="<?php echo esc_url( home_url( '/histoire/#symboles' ) ); ?>">Armoiries &amp; symboles</a></li>
            <li><a href="<?php echo esc_url( home_url( '/histoire/#atouts' ) ); ?>">Identité &amp; atouts</a></li>
            <li><a href="<?php echo esc_url( home_url( '/pdc/' ) ); ?>">PDC 2023-2027</a></li>
            <li><a href="<?php echo esc_url( home_url( '/investir/' ) ); ?>">Investir à Zio 1</a></li>
            <li><a href="<?php echo esc_url( home_url( '/medias/' ) ); ?>">Médias &amp; photothèque</a></li>
          </ul>
        </div>
        <div>
          <h2>Services</h2>
          <ul>
            <li><a href="<?php echo esc_url( home_url( '/demarches/' ) ); ?>">État civil</a></li>
            <li><a href="<?php echo esc_url( home_url( '/actes/' ) ); ?>">Actes administratifs</a></li>
            <li><a href="<?php echo esc_url( home_url( '/actes/#foncier' ) ); ?>">Foncier &amp; urbanisme</a></li>
            <li><a href="<?php echo esc_url( home_url( '/actes/#voirie' ) ); ?>">Voirie &amp; assainissement</a></li>
            <li><a href="<?php echo esc_url( home_url( '/bureau-du-citoyen/' ) ); ?>">Bureau du citoyen</a></li>
          </ul>
        </div>
        <div>
          <h2>Restons en contact</h2>
          <p>Recevez les communiqués et actualités de la commune.</p>
          <ul>
            <li><a href="https://www.facebook.com/Communezio1" target="_blank" rel="noopener">Facebook</a></li>
            <li><a href="https://www.tiktok.com/@commune_zio1" target="_blank" rel="noopener">TikTok</a></li>
            <li><a href="https://www.youtube.com/@Zio1Commune" target="_blank" rel="noopener">YouTube</a></li>
            <li><a href="mailto:communedezio1@gmail.com">communedezio1@gmail.com</a></li>
            <li><a href="mailto:tsevieville@yahoo.fr">tsevieville@yahoo.fr</a></li>
            <li><a href="<?php echo esc_url( home_url( '/contact/' ) ); ?>">Nous écrire</a></li>
          </ul>
        </div>
      </div>
      <div class="foot-bottom">
        <span>© <span id="year"></span> Commune de Zio 1 — Tous droits réservés.</span>
        <span>Site réalisé dans le cadre de la communication communale. · <a href="<?php echo esc_url( home_url( '/mentions-legales/' ) ); ?>">Mentions légales</a> · <a href="<?php echo esc_url( home_url( '/donnees-personnelles/' ) ); ?>">Données personnelles</a></span>
      </div>
    </div>
  </footer>

  <?php wp_footer(); ?>
</body>
</html>
