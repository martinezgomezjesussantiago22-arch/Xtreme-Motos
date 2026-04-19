<?php
session_start();
include_once 'Conexion.php'; // Conexión a la base de datos

// --- 1. CONSULTA PARA EL BANNER (CARRUSEL) ---
$sqlBanner = "SELECT * FROM Web_Banner WHERE activo = 1 ORDER BY orden ASC";
$resultBanner = $conn->query($sqlBanner);
$banners = [];
if ($resultBanner && $resultBanner->num_rows > 0) {
    while($row = $resultBanner->fetch_assoc()) {
        $banners[] = $row;
    }
}

// --- 2. CONSULTA PARA PRODUCTOS ---
// Trae los 3 primeros productos con stock para mostrar en "Destacados"
$sqlProductos = "SELECT P.*, M.nombre_marca 
                 FROM Producto P 
                 JOIN Marca M ON P.marca_id = M.id_marca 
                 WHERE P.stock_actual > 0
                 LIMIT 3";
$resultProductos = $conn->query($sqlProductos);
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>XTREME MOTOS | Performance Unleashed</title>
    <link rel="stylesheet" href="Estilos/Estilos.css">
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
</head>
<body>
    <nav class="navbar flex items-center justify-between" id="navbar">
        <div class="brand-container">
            <div class="logo-container">
                <div class="logo-glow"></div> 
                <img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos" class="logo-img">
            </div>
            <div>
                <h1 class="brand-title">XTREME MOTOS</h1>
                <p class="brand-subtitle">PERFORMANCE UNLEASHED</p>
            </div>
        </div>

        <div class="hidden md-flex gap-8">
            <a href="index.php" class="nav-link">Inicio</a>
            <a href="#catalogo" class="nav-link">Equipamiento</a>
            <a href="#" class="nav-link">Accesorios</a>
            <a href="#guias" class="nav-link">Guías</a>
            <a href="#asesor" class="nav-link">Consejos</a>
            <a href="#contacto" class="nav-link">Contacto</a>
        </div>

        <div class="flex items-center gap-4">
            
            <?php if (isset($_SESSION['user_id'])): ?>
                <span class="user-name-display">Hola, <?php echo htmlspecialchars($_SESSION['user_name'] ?? 'Usuario'); ?></span>
                
                <a href="Perfil.php" class="nav-icon-btn user-btn icon-btn" title="Mi Perfil">
                    <img src="Imagenes/icons8-usuario-48.png" alt="Usuario" class="icon-img-nav">
                </a>
                
                <a href="CerrarSesion.php" class="nav-icon-btn logout-btn" title="Cerrar Sesión">
                    <svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path>
                        <polyline points="16 17 21 12 16 7"></polyline>
                        <line x1="21" y1="12" x2="9" y2="12"></line>
                    </svg>
                </a>
            <?php else: ?>
                <a href="InicioSesion.php" class="nav-icon-btn user-btn icon-btn" title="Iniciar Sesión">
                    <img src="Imagenes/icons8-usuario-48.png" alt="Login" class="icon-img-nav">
                </a>
            <?php endif; ?>

            <button class="md-hidden nav-icon-btn">
                <svg class="icon" viewBox="0 0 24 24"><line x1="3" y1="12" x2="21" y2="12"></line><line x1="3" y1="6" x2="21" y2="6"></line><line x1="3" y1="18" x2="21" y2="18"></line></svg>
            </button>
        </div>
    </nav>

    <header class="carousel-container" id="heroCarousel">
        <?php 
        $i = 0;
        foreach ($banners as $banner): 
            $activeClass = ($i === 0) ? 'active' : ''; 
        ?>
            <div class="slide <?php echo $activeClass; ?>">
                <img src="<?php echo htmlspecialchars($banner['url_imagen_fondo']); ?>" alt="Banner" class="slide-bg-img">
                <div class="container slide-content">
                    <div class="slide-header">
                        <div class="slide-line"></div>
                        <span class="slide-subtitle"><?php echo htmlspecialchars($banner['texto_pequeno']); ?></span>
                    </div>
                        
                    <h2>
                        <?php echo htmlspecialchars($banner['titulo_principal']); ?>
                        <br>
                        <span class="text-purple">
                            <?php echo htmlspecialchars($banner['titulo_morado']); ?>
                        </span>
                    </h2>

                    <p class="slide-desc"><?php echo htmlspecialchars($banner['descripcion']); ?></p>
                    <div class="flex gap-4">
                        <a href="<?php echo htmlspecialchars($banner['enlace_boton']); ?>" class="btn btn-neon">
                            <?php echo htmlspecialchars($banner['texto_boton']); ?> 
                            <svg class="icon-sm" viewBox="0 0 24 24"><line x1="5" y1="12" x2="19" y2="12"></line><polyline points="12 5 19 12 12 19"></polyline></svg>
                        </a>
                    </div>
                </div>
            </div>
        <?php 
            $i++;
        endforeach; 
        ?>

        <button class="carousel-btn prev-btn" onclick="prevSlide()">
            <svg class="icon" viewBox="0 0 24 24"><polyline points="15 18 9 12 15 6"></polyline></svg>
        </button>
        <button class="carousel-btn next-btn" onclick="nextSlide()">
            <svg class="icon" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg>
        </button>

        <div class="indicators">
            <?php for ($j = 0; $j < count($banners); $j++): 
                $activeDot = ($j === 0) ? 'active' : '';
            ?>
                <div class="dot <?php echo $activeDot; ?>" onclick="goToSlide(<?php echo $j; ?>)"></div>
            <?php endfor; ?>
        </div>
    </header>

    <section id="catalogo" class="section">
        <div class="container">
            <div class="text-center section-header">
                <span class="text-gray uppercase tracking-wide font-bold">Nuestro Catálogo</span>
                <h2 class="section-title">LO MÁS VENDIDO</h2>
                <p class="text-gray mt-4">Descubre los accesorios más populares del momento.</p>
            </div>

            <div class="grid grid-cols-3">
                <?php 
                if ($resultProductos && $resultProductos->num_rows > 0) {
                    while($prod = $resultProductos->fetch_assoc()) {
                ?>
                    <div class="card">
                        <div class="card-img">
                            <img src="<?php echo htmlspecialchars($prod['url_imagenPro']); ?>" alt="<?php echo htmlspecialchars($prod['nombrePro']); ?>">
                            <div class="card-badge bg-neon">
                                <svg class="icon text-white" viewBox="0 0 24 24"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon></svg>
                            </div>
                        </div>
                        <div class="card-body">
                            <h3 class="card-title"><?php echo htmlspecialchars($prod['nombrePro']); ?></h3>
                            <p class="text-gray card-desc"><?php echo htmlspecialchars(substr($prod['descripcionPro'], 0, 80)) . '...'; ?></p>
                            
                            <ul class="feature-list">
                                <li><span class="bullet"></span> Marca: <?php echo htmlspecialchars($prod['nombre_marca']); ?></li>
                                <li><span class="bullet"></span> Garantía: <?php echo $prod['tiempo_garantia_meses']; ?> Meses</li>
                                <li><span class="bullet"></span> Reserva anticipada</li>
                            </ul>
                            
                            <div class="flex justify-between items-center mt-auto">
                                <div>
                                    <p class="uppercase text-gray text-xs">Precio</p>
                                    <p class="card-price">$<?php echo number_format($prod['precio_unitario']); ?></p>
                                </div>
                                <a href="ProductoDetalle.php?id=<?php echo $prod['id_producto']; ?>" class="btn btn-neon btn-sm">
                                    Ver Detalle <svg class="icon-sm" viewBox="0 0 24 24"><line x1="5" y1="12" x2="19" y2="12"></line><polyline points="12 5 19 12 12 19"></polyline></svg>
                                </a>
                            </div>
                        </div>
                    </div>
                <?php 
                    } 
                } else {
                    echo "<p class='text-center text-gray'>No hay productos disponibles por el momento.</p>";
                }
                ?>
            </div>
        </div>
    </section>

    <section id="guias" class="section border-top">
    <div class="container">
        <div class="text-center section-header">
            <span class="text-gray uppercase tracking-wide font-bold">Conocimiento</span>
            <h2 class="section-title">GUÍAS Y CONSEJOS</h2>
            <p class="text-gray mt-4">Todo lo que necesitas saber para ser un mejor motociclista.</p>
        </div>

        <div class="grid grid-cols-3 gap-6">
            
            <div class="guide-card">
                <div class="icon-box bg-neon">
                    <svg class="icon" viewBox="0 0 24 24"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                </div>
                <h3 class="card-title">Seguridad vial</h3>
                <p class="text-gray card-desc">Aprende las mejores prácticas para conducir de forma segura.</p>
                <a href="guias.php?id=8" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>

            <div class="guide-card">
                <div class="icon-box" style="background: #db2777;">
                    <svg class="icon" viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                </div>
                <h3 class="card-title">Rutas épicas</h3>
                <p class="text-gray text-sm mb-4">Descubre los mejores caminos y destinos para tu moto.</p>
                <a href="guias.php?id=9" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>

            <div class="guide-card">
                <div class="icon-box" style="background: #2563eb;">
                    <svg class="icon" viewBox="0 0 24 24"><path d="M12 2a9 9 0 0 0-9 9v10h4a2 2 0 0 0 2-2v-2h6v2a2 2 0 0 0 2 2h4V11a9 9 0 0 0-9-9z"></path></svg>
                </div>
                <h3 class="card-title">Equipamiento</h3>
                <p class="text-gray text-sm mb-4">Guía completa de cascos, chaquetas y accesorios.</p>
                <a href="guias.php?id=10" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>

            <div class="guide-card">
                <div class="icon-box" style="background: #3b82f6;">
                    <svg class="icon" viewBox="0 0 24 24"><path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"></path></svg>
                </div>
                <h3 class="card-title">Mantenimiento</h3>
                <p class="text-gray text-sm mb-4">Consejos para mantener tu moto en perfecto estado.</p>
                <a href="guias.php?id=11" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>

            <div class="guide-card">
                <div class="icon-box bg-neon">
                    <svg class="icon" viewBox="0 0 24 24"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg>
                </div>
                <h3 class="card-title">Guías técnicas</h3>
                <p class="text-gray text-sm mb-4">Información detallada sobre mecánica y modificaciones.</p>
                <a href="guias.php?id=12" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>

            <div class="guide-card">
                <div class="icon-box" style="background: #4f46e5;">
                    <svg class="icon" viewBox="0 0 24 24"><polyline points="23 6 13.5 15.5 8.5 10.5 1 18"></polyline><polyline points="17 6 23 6 23 12"></polyline></svg>
                </div>
                <h3 class="card-title">Mejora tu técnica</h3>
                <p class="text-gray text-sm mb-4">Trucos y técnicas avanzadas de conducción.</p>
                <a href="guias.php?id=13" class="link-action">Explorar <svg class="icon-sm" viewBox="0 0 24 24"><polyline points="9 18 15 12 9 6"></polyline></svg></a>
            </div>
        </div>
    </section>

   <section class="section cta-section" id="asesor">
    <div class="container" style="position: relative; z-index: 2; text-align: center;">
        <span class="text-gray uppercase tracking-wide font-bold">¿No sabes qué comprar?</span>
        <h2 class="section-title mb-4">ASESOR DE EQUIPAMIENTO</h2>
        <p class="text-gray mx-auto mb-8" style="max-width: 600px;">Selecciona tu moto y tu estilo, y nuestra IA te llevará al catálogo perfecto para ti.</p>
        
        <form class="advisor-form" onsubmit="return false;">
            <div class="flex flex-col md-flex-row gap-4 justify-center items-center">
                
                <select id="moto-type" class="advisor-select">
                    <option value="">Selecciona tu tipo de moto</option>
                    <option value="sport">Deportiva / Pista</option>
                    <option value="cruiser">Cruiser / Custom</option>
                    <option value="offroad">Todo Terreno / Enduro</option>
                    <option value="scooter">Scooter / Urbana</option>
                </select>

                <select id="riding-style" class="advisor-select">
                    <option value="">Selecciona tu estilo</option>
                    <option value="city">Ciudad (Diario)</option>
                    <option value="highway">Carretera (Viajes)</option>
                    <option value="track">Circuito / Competencia</option>
                    <option value="adventure">Aventura / Off-road</option>
                </select>

                <button type="button" class="btn btn-neon" onclick="getRecommendation()">
                    Ver Recomendaciones
                </button>
            </div>
        </form>
    </div>
    </section>
    <footer id="contacto" class="section-footer">
        <div class="container">
            <div class="grid grid-cols-4 gap-8 mb-12">
                <div>
                    <div class="flex items-center gap-2 mb-6">
                        <div class="logo-container logo-sm">
                            <div class="logo-glow"></div> 
                            <img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos" class="logo-img">
                        </div>
                            <div>
                                <h3 style="font-size: 1rem;">XTREME MOTOS</h3>
                                <p style="font-size: 0.6rem; color: var(--neon-purple);">PERFORMANCE UNLEASHED</p>
                            </div>
                    </div>
                    <p class="mb-6" style="line-height: 1.6;">Tu destino para motocicletas de alto rendimiento, accesorios premium y el mejor asesoramiento del mercado.</p>
                    <div class="flex gap-4">
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-facebook-50.png" alt="Facebook" class="social-img"></a>
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-instagram-50.png" alt="Instagram" class="social-img"></a>
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-x-50.png" alt="Twitter" class="social-img"></a>
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-youtube-50.png" alt="YouTube" class="social-img"></a>
                    </div>
                </div>

                <div>
                    <h4 class="mb-6">ENLACES RÁPIDOS</h4>
                    <ul class="footer-list">
                        <li><a href="index.php" class="footer-link">Inicio</a></li>
                        <li><a href="#catalogo" class="footer-link">Equipamiento</a></li>
                        <li><a href="#" class="footer-link">Accesorios</a></li>
                        <li><a href="#guias" class="footer-link">Guías</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="mb-6">SOPORTE</h4>
                    <ul class="footer-list">
                        <li><a href="#" class="footer-link">Consejos</a></li>
                        <li><a href="#contacto" class="footer-link">Contacto</a></li>
                        <li><a href="#" class="footer-link">Garantía</a></li>
                        <li><a href="#" class="footer-link">Financiamiento</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="mb-6">CONTACTO</h4>
                    <ul class="footer-list">
                        <li class="flex items-center gap-2"><svg class="icon-sm text-purple" viewBox="0 0 24 24"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg> info@xtrememotos.com</li>
                        <li class="flex items-center gap-2"><svg class="icon-sm text-purple" viewBox="0 0 24 24"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path></svg> +57 (320) 453-1350</li>
                        <li class="flex items-center gap-2"><svg class="icon-sm text-purple" viewBox="0 0 24 24"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg> Av. Principal 123</li>
                    </ul>
                </div>
            </div>

            <div class="footer-copyright">
                <p>&copy; 2025 XTREME MOTOS. Todos los derechos reservados.</p>
            </div>
        </div>
    </footer>
    <script src="Scrips/JS.js"></script>
</body>
</html>