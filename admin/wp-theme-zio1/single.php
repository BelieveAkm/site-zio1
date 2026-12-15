<?php
/**
 * Gabarit d'une actualité.
 *
 * @package zio1
 */
get_header();
while ( have_posts() ) :
	the_post();
	?>
	<div class="page-hero">
		<div class="container">
			<div class="crumbs"><a href="<?php echo esc_url( home_url( '/' ) ); ?>">Accueil</a><span>›</span> <a href="<?php echo esc_url( home_url( '/actualites/' ) ); ?>">Actualités</a><span>›</span> <?php the_title(); ?></div>
			<h1><?php the_title(); ?></h1>
			<p><?php echo esc_html( get_the_date() ); ?></p>
		</div>
	</div>
	<section>
		<div class="container prose">
			<?php if ( has_post_thumbnail() ) : ?>
				<p><img src="<?php echo esc_url( get_the_post_thumbnail_url( null, 'large' ) ); ?>" alt=""></p>
			<?php endif; ?>
			<?php the_content(); ?>
			<p class="mt24"><a class="btn btn-green" href="<?php echo esc_url( home_url( '/actualites/' ) ); ?>">← Retour aux actualités</a></p>
		</div>
	</section>
	<?php
endwhile;
get_footer();
