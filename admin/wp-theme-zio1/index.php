<?php
/**
 * Liste des actualités (et gabarit de repli).
 *
 * @package zio1
 */
get_header();
?>
<div class="page-hero">
	<div class="container">
		<div class="crumbs"><a href="<?php echo esc_url( home_url( '/' ) ); ?>">Accueil</a><span>›</span> Actualités</div>
		<h1>Actualités</h1>
		<p>Les dernières informations de la commune.</p>
	</div>
</div>
<section>
	<div class="container">
		<div class="news-grid">
			<?php if ( have_posts() ) : ?>
				<?php
				while ( have_posts() ) :
					the_post();
					?>
					<article class="news-item">
						<div class="news-card">
							<?php if ( has_post_thumbnail() ) : ?>
								<div class="news-img" style="background-image:url('<?php echo esc_url( get_the_post_thumbnail_url( null, 'large' ) ); ?>')"></div>
							<?php endif; ?>
							<div class="news-body">
								<span class="tag red"><?php echo esc_html( get_the_date( 'F Y' ) ); ?></span>
								<h3><a href="<?php the_permalink(); ?>"><?php the_title(); ?></a></h3>
								<?php the_excerpt(); ?>
								<span class="meta"><?php echo esc_html( get_the_date( 'j F Y' ) ); ?></span>
								<a class="more" href="<?php the_permalink(); ?>">Lire la suite →</a>
							</div>
						</div>
					</article>
					<?php
				endwhile;
				?>
			<?php else : ?>
				<p>Aucune actualité pour le moment.</p>
			<?php endif; ?>
		</div>
		<div class="mt40"><?php the_posts_pagination(); ?></div>
	</div>
</section>
<?php
get_footer();
