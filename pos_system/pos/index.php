<?php
/**
 * Laravel - A PHP Framework For Web Artisans
 * Loader script for Azure App Service
 */

// Redirect to public folder
$uri = urldecode(
    parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH)
);

// Serve static files directly
if ($uri !== '/' && file_exists(__DIR__.'/public'.$uri)) {
    return false;
}

// Bootstrap Laravel
require_once __DIR__.'/public/index.php';
