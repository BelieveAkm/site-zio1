<?php
/**
 * Gabarit des pages.
 *
 * @package zio1
 */
get_header();
while ( have_posts() ) :
	the_post();
	?>
	<div class="page-hero">
		<div class="container">
			<div class="crumbs"><a href="<?php echo esc_url( home_url( '/' ) ); ?>">Accueil</a><span>›</span> <?php the_title(); ?></div>
			<h1><?php the_title(); ?></h1>
			<?php if ( has_excerpt() ) : ?>
				<p><?php echo esc_html( get_the_excerpt() ); ?></p>
			<?php endif; ?>
		</div>
	</div>
	<?php the_content(); ?>
	<?php
endwhile;
get_footer();
