<?php
/**
 * Fonctions du thème Zio 1 - Commune de Zio 1.
 *
 * @package zio1
 */

/**
 * Réglages de base du thème.
 */
function zio1_setup() {
	add_theme_support( 'title-tag' );
	add_theme_support( 'post-thumbnails' );
	add_theme_support( 'automatic-feed-links' );
	add_theme_support(
		'html5',
		array( 'search-form', 'comment-form', 'comment-list', 'gallery', 'caption', 'style', 'script' )
	);
	register_nav_menus(
		array(
			'principal' => 'Menu principal',
		)
	);
}
add_action( 'after_setup_theme', 'zio1_setup' );

/**
 * Feuille de style et script du site.
 */
function zio1_assets() {
	wp_enqueue_style( 'zio1-style', get_stylesheet_uri(), array(), '1.0' );
	wp_enqueue_script( 'zio1-main', get_template_directory_uri() . '/assets/main.js', array(), '1.0', true );
}
add_action( 'wp_enqueue_scripts', 'zio1_assets' );

/**
 * Rendu du menu principal (deux niveaux, classes du design d'origine).
 */
function zio1_menu() {
	$locations = get_nav_menu_locations();
	$items     = array();
	if ( ! empty( $locations['principal'] ) ) {
		$items = wp_get_nav_menu_items( $locations['principal'] );
	}
	if ( ! $items ) {
		return;
	}

	$by_parent = array();
	foreach ( $items as $item ) {
		$by_parent[ (int) $item->menu_item_parent ][] = $item;
	}
	if ( empty( $by_parent[0] ) ) {
		return;
	}

	echo '<ul>';
	foreach ( $by_parent[0] as $item ) {
		$children = isset( $by_parent[ $item->ID ] ) ? $by_parent[ $item->ID ] : array();
		echo $children ? '<li class="has-sub">' : '<li>';
		$classes = array_filter(
			(array) $item->classes,
			function ( $class ) {
				return $class && 0 !== strpos( $class, 'menu-item' );
			}
		);
		$class_attr = $classes ? ' class="' . esc_attr( implode( ' ', $classes ) ) . '"' : '';
		echo '<a' . $class_attr . ' href="' . esc_url( $item->url ) . '"' . ( $children ? ' aria-haspopup="true" aria-expanded="false"' : '' ) . '>';
		echo '<span class="menu-label">' . esc_html( $item->title ) . '</span>';
		if ( $item->description ) {
			echo '<span class="menu-desc">' . esc_html( $item->description ) . '</span>';
		}
		if ( $children ) {
			echo '<span class="caret" aria-hidden="true"></span>';
		}
		echo '</a>';
		if ( $children ) {
			echo '<div class="submenu">';
			foreach ( $children as $child ) {
				echo '<a href="' . esc_url( $child->url ) . '">' . esc_html( $child->title ) . '</a>';
			}
			echo '</div>';
		}
		echo '</li>';
	}
	echo '</ul>';
}

/**
 * Longueur de l'extrait des actualités.
 */
function zio1_excerpt_length() {
	return 34;
}
add_filter( 'excerpt_length', 'zio1_excerpt_length' );

/**
 * Formulaire de contact natif : [zio1_contact_form].
 */
function zio1_contact_form_handler() {
	$back = wp_get_referer() ? wp_get_referer() : home_url( '/contact/' );
	$back = remove_query_arg( array( 'envoi' ), $back );

	if ( ! isset( $_POST['zio1_contact_nonce'] ) || ! wp_verify_nonce( sanitize_key( $_POST['zio1_contact_nonce'] ), 'zio1_contact' ) ) {
		wp_safe_redirect( add_query_arg( 'envoi', 'erreur', $back ) );
		exit;
	}
	// Piège à robots : le champ caché doit rester vide.
	if ( ! empty( $_POST['site_web'] ) ) {
		wp_safe_redirect( add_query_arg( 'envoi', 'ok', $back ) );
		exit;
	}

	$nom     = sanitize_text_field( wp_unslash( isset( $_POST['nom'] ) ? $_POST['nom'] : '' ) );
	$email   = sanitize_email( wp_unslash( isset( $_POST['email'] ) ? $_POST['email'] : '' ) );
	$tel     = sanitize_text_field( wp_unslash( isset( $_POST['tel'] ) ? $_POST['tel'] : '' ) );
	$objet   = sanitize_text_field( wp_unslash( isset( $_POST['objet'] ) ? $_POST['objet'] : '' ) );
	$message = sanitize_textarea_field( wp_unslash( isset( $_POST['message'] ) ? $_POST['message'] : '' ) );

	if ( ! $nom || ! is_email( $email ) || ! $message ) {
		wp_safe_redirect( add_query_arg( 'envoi', 'erreur', $back ) );
		exit;
	}

	$sujet  = 'Message du site' . ( $objet ? ' : ' . $objet : '' );
	$corps  = "Nom : $nom\nE-mail : $email\nTéléphone : $tel\nObjet : $objet\n\n$message";
	$entetes = array( 'Reply-To: ' . $nom . ' <' . $email . '>' );
	$envoye  = wp_mail( get_option( 'admin_email' ), $sujet, $corps, $entetes );

	wp_safe_redirect( add_query_arg( 'envoi', $envoye ? 'ok' : 'erreur', $back ) );
	exit;
}
add_action( 'admin_post_nopriv_zio1_contact', 'zio1_contact_form_handler' );
add_action( 'admin_post_zio1_contact', 'zio1_contact_form_handler' );

function zio1_contact_form() {
	$statut = '';
	if ( isset( $_GET['envoi'] ) ) {
		if ( 'ok' === $_GET['envoi'] ) {
			$statut = '<div class="notice"><span aria-hidden="true">✅</span> <span><strong>Message envoyé.</strong> La mairie vous répondra dans les meilleurs délais.</span></div>';
		} else {
			$statut = '<div class="notice red"><span aria-hidden="true">⚠️</span> <span><strong>Envoi impossible.</strong> Réessayez ou écrivez à communedezio1@gmail.com.</span></div>';
		}
	}
	ob_start();
	echo $statut;
	?>
	<form class="form" method="post" action="<?php echo esc_url( admin_url( 'admin-post.php' ) ); ?>">
		<input type="hidden" name="action" value="zio1_contact">
		<?php wp_nonce_field( 'zio1_contact', 'zio1_contact_nonce' ); ?>
		<p style="display:none"><label>Ne pas remplir <input type="text" name="site_web" tabindex="-1" autocomplete="off"></label></p>
		<label for="z-nom">Nom et prénom *</label>
		<input type="text" id="z-nom" name="nom" required>
		<label for="z-email">Adresse e-mail *</label>
		<input type="email" id="z-email" name="email" required>
		<label for="z-tel">Téléphone</label>
		<input type="tel" id="z-tel" name="tel">
		<label for="z-objet">Objet *</label>
		<input type="text" id="z-objet" name="objet" required>
		<label for="z-message">Votre message *</label>
		<textarea id="z-message" name="message" rows="6" required></textarea>
		<p><button class="btn btn-green" type="submit">Envoyer le message</button></p>
	</form>
	<?php
	return ob_get_clean();
}
add_shortcode( 'zio1_contact_form', 'zio1_contact_form' );

/**
 * Expéditeur des e-mails du site.
 */
add_filter( 'wp_mail_from', function ( $from ) { return get_option( 'admin_email' ); } );
add_filter( 'wp_mail_from_name', function ( $name ) { return get_bloginfo( 'name' ); } );
