<?php
/**
 * Page 404.
 *
 * @package zio1
 */
get_header();
?>
<div class="page-hero">
	<div class="container">
		<div class="crumbs"><a href="<?php echo esc_url( home_url( '/' ) ); ?>">Accueil</a><span>›</span> Page introuvable</div>
		<h1>Page introuvable</h1>
		<p>La page que vous cherchez n'existe pas ou a été déplacée.</p>
	</div>
</div>
<section>
	<div class="container prose">
		<h2>Que faire ?</h2>
		<p>Vérifiez l'adresse saisie, ou repartez depuis l'une de ces pages :</p>
		<ul>
			<li><a href="<?php echo esc_url( home_url( '/' ) ); ?>">Accueil</a></li>
			<li><a href="<?php echo esc_url( home_url( '/histoire/' ) ); ?>">Histoire &amp; identité</a></li>
			<li><a href="<?php echo esc_url( home_url( '/demarches/' ) ); ?>">État civil</a></li>
			<li><a href="<?php echo esc_url( home_url( '/actes/' ) ); ?>">Actes administratifs</a></li>
			<li><a href="<?php echo esc_url( home_url( '/developpement/' ) ); ?>">Développement &amp; projets</a></li>
			<li><a href="<?php echo esc_url( home_url( '/medias/' ) ); ?>">Médias</a></li>
			<li><a href="<?php echo esc_url( home_url( '/contact/' ) ); ?>">Contact</a></li>
		</ul>
	</div>
</section>
<?php
get_footer();
