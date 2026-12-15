<?php
/**
 * Page d'accueil : le contenu comprend le bandeau d'accueil et les sections.
 *
 * @package zio1
 */
get_header();
while ( have_posts() ) :
	the_post();
	the_content();
endwhile;
get_footer();
