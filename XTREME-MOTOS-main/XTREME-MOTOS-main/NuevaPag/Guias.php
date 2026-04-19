<?php
session_start();
include_once 'Conexion.php'; // Cambia a 'db.php' si tu archivo se llama así

// 1. ID DE LA GUÍA
$id_publicacion = isset($_GET['id']) ? (int)$_GET['id'] : 8;

// 2. PROCESAR COMENTARIO
$mensaje_comentario = "";
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['enviar_comentario'])) {
    if (isset($_SESSION['user_id'])) {
        $comentario = trim($_POST['comentario']);
        $id_usuario_sesion = $_SESSION['user_id']; // Este es el ID del Usuario general
        
        if (!empty($comentario)) {
            
            // PASO CLAVE: Buscar el id_cliente real de este usuario
            $sqlBuscaCliente = "SELECT id_cliente FROM Cliente WHERE usuario_id = $id_usuario_sesion LIMIT 1";
            $resCliente = $conn->query($sqlBuscaCliente);
            
            if ($resCliente && $resCliente->num_rows > 0) {
                // Sí encontramos al cliente, sacamos su ID real
                $filaCliente = $resCliente->fetch_assoc();
                $cliente_id_real = $filaCliente['id_cliente'];
                
                // Ahora sí, insertamos el comentario con el cliente_id correcto
                $sqlInsert = "INSERT INTO Comentario (contenido, publicacion_id, cliente_id, fecha_comentario) VALUES (?, ?, ?, NOW())";
                $stmt = $conn->prepare($sqlInsert);
                $stmt->bind_param("sii", $comentario, $id_publicacion, $cliente_id_real);
                
                if ($stmt->execute()) {
                    $mensaje_comentario = "<div class='alert-success'>¡Comentario publicado con éxito!</div>";
                } else {
                    $mensaje_comentario = "<div class='alert-error'>Error al guardar en la base de datos.</div>";
                }
            } else {
                // El usuario inició sesión, pero no existe en la tabla Cliente (Quizás es Administrador)
                $mensaje_comentario = "<div class='alert-error'>Error: Tu perfil no está registrado como Cliente, no puedes comentar.</div>";
            }
        }
    } else {
        $mensaje_comentario = "<div class='alert-error'>Debes iniciar sesión para comentar.</div>";
    }
}

// ELIMINAR COMENTARIO
if (isset($_POST['eliminar_comentario']) && isset($_POST['id_comentario'])) {
    $id_com = (int)$_POST['id_comentario'];
    $codigo = $_POST['codigo_autorizacion'];
    
    if ($codigo === "1234") { 
        $sqlDel = "DELETE FROM Comentario WHERE id_comentario = $id_com";
        if ($conn->query($sqlDel)) {
            $mensaje_comentario = "<div class='alert-success'>Comentario eliminado.</div>";
        }
    } else {
        $mensaje_comentario = "<div class='alert-error'>Código de autorización incorrecto.</div>";
    }
}

// 3. CONSULTAR DATOS DE LA GUÍA
$sqlPub = "SELECT * FROM Publicacion WHERE id_publicacion = $id_publicacion";
$resPub = $conn->query($sqlPub);
$publicacion = $resPub->fetch_assoc();

if (!$publicacion) {
    $publicacion = [
        'titulo' => 'Guía no encontrada', 
        'contenido' => 'Lo sentimos, el artículo que buscas no está disponible o ha sido movido.',
        'fecha_publicacion' => date('Y-m-d')
    ];
}

// 4. CONSULTAR COMENTARIOS
$sqlComentarios = "
    SELECT C.*, Cl.nombreCli
    FROM Comentario C 
    JOIN Cliente Cl ON C.cliente_id = Cl.id_cliente
    WHERE C.publicacion_id = $id_publicacion 
    ORDER BY C.fecha_comentario DESC
";
$resComentarios = $conn->query($sqlComentarios);
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo htmlspecialchars($publicacion['titulo']); ?> | Guías XTREME MOTOS</title>
    
    <link rel="stylesheet" href="Estilos/Estilos.css">
    <link rel="stylesheet" href="Estilos/EstilosGuias.css">
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
    
</head>
<body>

    <nav class="navbar flex items-center justify-between" id="navbar" style="z-index: 1000; position: fixed; width: 100%; top: 0;">
        <div class="brand-container">
            <div class="logo-container">
                <div class="logo-glow"></div> 
                <img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos" class="logo-img">
            </div>
            <div>
                <h1 class="brand-title"><a href="index.php" style="color:white; text-decoration:none;">XTREME MOTOS</a></h1>
                <p class="brand-subtitle">PERFORMANCE UNLEASHED</p>
            </div>
        </div>

        <div class="hidden md-flex gap-8">
            <a href="index.php" class="nav-link">Inicio</a>
            <a href="index.php#catalogo" class="nav-link">Motos</a>
            <a href="index.php#guias" class="nav-link active">Guías</a>
            <a href="#contacto" class="nav-link">Contacto</a>
        </div>

        <div class="flex items-center gap-4">
            <a href="InicioSesion.php" class="nav-icon-btn user-btn icon-btn">
                <img src="Imagenes/icons8-usuario-48.png" alt="Login" class="icon-img-nav">
            </a>
            <button class="md-hidden nav-icon-btn">
                <svg class="icon" viewBox="0 0 24 24"><line x1="3" y1="12" x2="21" y2="12"></line><line x1="3" y1="6" x2="21" y2="6"></line><line x1="3" y1="18" x2="21" y2="18"></line></svg>
            </button>
        </div>
    </nav>

    <div id="particles-js"></div>

    <div class="guide-container">
        
        <a href="index.php#guias" class="back-link-btn">← Volver a Guías</a>

        <header class="guide-header">
            <h1 class="guide-title"><?php echo htmlspecialchars($publicacion['titulo']); ?></h1>
            <div class="guide-meta">
                SECCIÓN: GUÍAS ESENCIALES | PUBLICADO: <?php echo date('d M, Y', strtotime($publicacion['fecha_publicacion'])); ?>
            </div>
        </header>

        <main class="guide-content">
            <?php 
            // Muestra el contenido HTML guardado en la base de datos
            echo html_entity_decode($publicacion['contenido']); 
            ?>
        </main>

        <section class="comments-section">
            <h2 class="comments-header">DEJA TU OPINIÓN</h2>
            
            <?php echo $mensaje_comentario; ?>

            <?php if (isset($_SESSION['user_id'])): ?>
                <form method="POST" action="">
                    <textarea name="comentario" rows="3" class="dark-input" required placeholder="Comparte tu experiencia o dudas sobre esta guía..."></textarea>
                    <div style="text-align: right;">
                        <button type="submit" name="enviar_comentario" class="btn btn-neon">Publicar Comentario</button>
                    </div>
                </form>
            <?php else: ?>
                <div style="text-align: center; background: rgba(255,255,255,0.05); padding: 20px; border-radius: 8px;">
                    <p class="text-white">Para participar en la discusión, debes <a href="InicioSesion.php" style="color:var(--neon-purple); font-weight:bold;">Iniciar Sesión</a>.</p>
                </div>
            <?php endif; ?>

            <div style="margin-top: 30px;">
                <?php if ($resComentarios && $resComentarios->num_rows > 0): ?>
                    <?php while($com = $resComentarios->fetch_assoc()): ?>
                        <?php $nombreMostrar = !empty($com['nombreCli']) ? $com['nombreCli'] : "Usuario Anónimo"; ?>
                        
                        <div class="comment-box">
                            <div class="comment-author">
                                <span><?php echo htmlspecialchars($nombreMostrar); ?></span>
                                
                                <div style="display: flex; gap: 10px; align-items: center;">
                                    <span class="comment-date"><?php echo date('d/m/Y', strtotime($com['fecha_comentario'])); ?></span>
                                    
                                    <?php if (isset($_SESSION['user_id'])): ?>
                                        <form method="POST" action="" style="margin:0;" onsubmit="return confirmDelete(this);">
                                            <input type="hidden" name="id_comentario" value="<?php echo $com['id_comentario']; ?>">
                                            <input type="hidden" name="codigo_autorizacion" class="codigo_secreto" value="">
                                            <button type="submit" name="eliminar_comentario" class="btn-delete">Eliminar</button>
                                        </form>
                                    <?php endif; ?>
                                </div>
                            </div>
                            <p class="comment-content">
                                <?php echo nl2br(htmlspecialchars($com['contenido'])); ?>
                            </p>
                        </div>
                    <?php endwhile; ?>
                <?php else: ?>
                    <p style="color: #666; font-style: italic; text-align: center;">Aún no hay comentarios. ¡Sé el primero en opinar!</p>
                <?php endif; ?>
            </div>
        </section>

    </div>

    <footer id="contacto" class="section-footer" style="position: relative; z-index: 2;">
        <div class="container">
            <div class="grid grid-cols-4 gap-8 mb-12">
                <div>
                    <div class="flex items-center gap-2 mb-6">
                        <div class="logo-container logo-sm">
                            <div class="logo-glow"></div> 
                                <img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos" class="logo-img">
                        </div>
                        <div>
                            <h3 style="font-size: 1rem; color:white;">XTREME MOTOS</h3>
                            <p style="font-size: 0.6rem; color: var(--neon-purple);">PERFORMANCE UNLEASHED</p>
                        </div>
                    </div>
                    <div class="flex gap-4">
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-facebook-50.png" class="social-img"></a>
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-instagram-50.png" class="social-img"></a>
                        <a href="#" class="social-btn"><img src="Imagenes/icons8-x-50.png" class="social-img"></a>
                    </div>
                </div>

                <div>
                    <h4 class="mb-6" style="color:white;">ENLACES RÁPIDOS</h4>
                    <ul class="footer-list">
                        <li><a href="index.php" class="footer-link">Inicio</a></li>
                        <li><a href="index.php#catalogo" class="footer-link">Equipamiento</a></li>
                        <li><a href="#" class="footer-link">Accesorios</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="mb-6" style="color:white;">SOPORTE</h4>
                    <ul class="footer-list">
                        <li><a href="#contacto" class="footer-link">Contacto</a></li>
                        <li><a href="#" class="footer-link">Garantía</a></li>
                    </ul>
                </div>

                <div>
                    <h4 class="mb-6" style="color:white;">CONTACTO</h4>
                    <p class="text-gray mb-2">info@xtrememotos.com</p>
                    <p class="text-gray">+57 (320) 453-1350</p>
                </div>
            </div>

            <div class="footer-copyright text-center" style="border-top: 1px solid rgba(255,255,255,0.1); padding-top: 20px; color: #666;">
                <p>&copy; 2025 XTREME MOTOS. Todos los derechos reservados.</p>
            </div>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/particles.js/2.0.0/particles.min.js"></script>
    <script src="Scrips/JS_Guias.js"></script>
</body>
</html>