<?php
session_start();
include_once('Conexion.php');

// Variables iniciales
$email = $password = "";
$errores = [];

// 1. Si ya hay sesión, redirigir según el rol
if (isset($_SESSION['user_id'])) {
    if ($_SESSION['rol'] === 'Cliente') {
        header("Location: index.php");
    } else {
        // Aquí podrías redirigir al panel de admin si ya está logueado
        header("Location: index.php"); 
    }
    exit;
}

// 2. Procesar el formulario
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    // Sanitizar
    $email = trim($_POST["email"] ?? "");
    $password = trim($_POST["password"] ?? "");

    // Validaciones básicas
    if (empty($email)) $errores[] = "Ingresa tu correo electrónico.";
    if (empty($password)) $errores[] = "Ingresa tu contraseña.";

    // 3. Verificar en Base de Datos (Tabla USUARIO)
    if (empty($errores)) {
        // Buscamos en Usuario (Login centralizado)
        $sql = "SELECT id_usuario, contrasena, rol, estado FROM Usuario WHERE email = ?";
        
        if (isset($conn) && $stmt = $conn->prepare($sql)) {
            $stmt->bind_param("s", $email);
            $stmt->execute();
            $resultado = $stmt->get_result();

            if ($resultado->num_rows === 1) {
                $usuario = $resultado->fetch_assoc();
                
                // Verificar estado
                if ($usuario['estado'] !== 'Activo') {
                    $errores[] = "Tu cuenta está inactiva. Contacta soporte.";
                } 
                // Verificar contraseña
                elseif (password_verify($password, $usuario['contrasena'])) {
                    
                    // --- LOGIN EXITOSO ---
                    $_SESSION['user_id'] = $usuario['id_usuario']; // ID de login
                    $_SESSION['rol'] = $usuario['rol'];            // Rol (Cliente, Admin...)

                    // --- LÓGICA DE REDIRECCIÓN POR ROL ---
                    if ($usuario['rol'] === 'Cliente') {
                        // Si es cliente, buscamos su nombre y ID de cliente para compras
                        $sqlCliente = "SELECT id_cliente, nombreCli, apellidoCli FROM Cliente WHERE usuario_id = ?";
                        $stmtCli = $conn->prepare($sqlCliente);
                        $stmtCli->bind_param("i", $usuario['id_usuario']);
                        $stmtCli->execute();
                        $resCli = $stmtCli->get_result();
                        
                        if ($cliente = $resCli->fetch_assoc()) {
                            $_SESSION['cliente_id'] = $cliente['id_cliente'];
                            $_SESSION['user_name'] = $cliente['nombreCli']; // Para mostrar "Hola Juan"
                        }
                        
                        header("Location: index.php"); // Ir a la tienda
                        exit;

                    } elseif ($usuario['rol'] === 'Administrador') {
                        // Aquí iría a la carpeta del admin
                        // header("Location: Admin/dashboard.php");
                        echo "Bienvenido Admin (Redirección pendiente)";
                        exit;

                    } elseif ($usuario['rol'] === 'Vendedor') {
                        // Aquí iría a la carpeta del empleado
                        // header("Location: Empleado/ventas.php");
                        echo "Bienvenido Vendedor (Redirección pendiente)";
                        exit;
                    }

                } else {
                    $errores[] = "La contraseña es incorrecta.";
                }
            } else {
                $errores[] = "No encontramos una cuenta con ese correo.";
            }
            $stmt->close();
        } else {
            $errores[] = "Error de conexión con la base de datos.";
        }
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Iniciar Sesión | Xtreme Motos</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
    
    <link rel="stylesheet" href="Estilos/EstiloLogin.css">
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h1>Bienvenido</h1>
            
            <?php if (isset($_SESSION['mensaje'])): ?>
                <div class="success">
                    <?= $_SESSION['mensaje']; unset($_SESSION['mensaje']); ?>
                </div>
            <?php endif; ?>

            <form method="post" action="<?php echo htmlspecialchars($_SERVER["PHP_SELF"]); ?>">
                
                <?php if (!empty($errores)): ?>
                    <div class="error">
                        <?php foreach ($errores as $error): ?>
                            <p style='margin:0;'>• <?= $error ?></p>
                        <?php endforeach; ?>
                    </div>
                <?php endif; ?>
                
                <div class="form-group">
                    <label for="email">Correo electrónico</label>
                    <input type="email" id="email" name="email" value="<?php echo htmlspecialchars($email); ?>" placeholder="ejemplo@correo.com" required>
                </div>
                
                <div class="form-group">
                    <label for="password">Contraseña</label>
                    <div class="password-wrapper">
                        <input type="password" id="password" name="password" placeholder="••••••••" required>
                        
                        <button type="button" class="toggle-password" onclick="togglePassword()">
                            <svg id="eye-icon" class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                            <svg id="eye-off-icon" class="icon-eye hidden" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path><line x1="1" y1="1" x2="23" y2="23"></line></svg>
                        </button>
                    </div>
                    
                    <a href="Recuperar.php" class="forgot-link">¿Olvidaste tu contraseña?</a>
                </div>
                
                <button type="submit" class="btn-login">Iniciar Sesión</button>
                
                <div class="register-link">
                    ¿No tienes cuenta? <a href="Registro.php">Regístrate aquí</a>
                </div>
            </form>
        </div>
        
        <div class="image-container">
            <a href="index.php" title="Volver al inicio">
                <img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos">
            </a>
        </div>
    </div>
    
    <script src="Scrips/JS_Contraseña.js"></script>
</body>
</html>