<?php
session_start();
include_once('Conexion.php');

$mensaje = '';
$mostrar_formulario = false;

// 1. VALIDAR SI EL USUARIO PASÓ POR LA VERIFICACIÓN DEL CÓDIGO
// Usamos la sesión que creamos en recuperar.php
if (isset($_SESSION['reset_usuario_id'])) {
    $id_usuario = $_SESSION['reset_usuario_id'];
    
    // Verificamos que el usuario aún tenga un token vigente en la BD (por seguridad)
    $stmt = $conn->prepare("SELECT id_usuario FROM usuario WHERE id_usuario = ? AND reset_expira > NOW() LIMIT 1");
    $stmt->bind_param("i", $id_usuario);
    $stmt->execute();
    $resultado = $stmt->get_result();
    
    if ($resultado->num_rows > 0) {
        $mostrar_formulario = true;
    } else {
        $mensaje = "<div class='alert error'>La sesión de recuperación ha expirado. Por favor, solicita un nuevo código.</div>";
    }
} else {
    // Si intentan entrar a esta página sin haber validado el código antes
    header("Location: recuperar.php");
    exit();
}

// 2. PROCESAR LA NUEVA CONTRASEÑA
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['nueva_password'])) {
    $pass1 = $_POST['nueva_password'];
    $pass2 = $_POST['confirmar_password'];

    if ($pass1 === $pass2) {
        // Encriptamos la contraseña para tu base de datos
        // Nota: Asegúrate de que el campo 'contrasena' en tu BD tenga longitud suficiente (255 chars)
        $password_segura = password_hash($pass1, PASSWORD_BCRYPT);

        // Actualizamos la contraseña y LIMPIAMOS los campos de recuperación
        $update = $conn->prepare("UPDATE usuario SET contrasena = ?, reset_token = NULL, reset_expira = NULL WHERE id_usuario = ?");
        $update->bind_param("si", $password_segura, $id_usuario);
        
        if ($update->execute()) {
            $mensaje = "<div class='alert success'>¡Contraseña actualizada con éxito! Ya puedes usar tu nueva clave.</div>";
            $mostrar_formulario = false; 
            // Limpiamos la sesión para que no puedan volver a entrar aquí sin permiso
            unset($_SESSION['reset_usuario_id']);
        } else {
            $mensaje = "<div class='alert error'>Hubo un error técnico. Inténtalo de nuevo.</div>";
        }
    } else {
        $mensaje = "<div class='alert error'>Las contraseñas no coinciden. Inténtalo de nuevo.</div>";
        $mostrar_formulario = true;
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nueva Contraseña | Xtreme Motos</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="Estilos/EstiloLogin.css">
    <style>
        .alert { padding: 12px; border-radius: 8px; margin-bottom: 20px; text-align: center; font-size: 0.9rem; }
        .alert.success { background: rgba(74, 222, 128, 0.2); border: 1px solid #4ade80; color: #4ade80; }
        .alert.error { background: rgba(255, 77, 77, 0.1); border: 1px solid #ff4d4d; color: #ff4d4d; }
        .form-group { text-align: left; margin-bottom: 15px; width: 100%; }
        label { color: #888; font-size: 0.75rem; text-transform: uppercase; display: block; margin-bottom: 5px; }
        input[type="password"] {
            width: 100%;
            padding: 12px;
            background: #1a1a1a;
            border: 1px solid #333;
            color: white;
            border-radius: 8px;
            outline: none;
        }
        input[type="password"]:focus { border-color: #7511D9; }
        .btn-primary {
            width: 100%;
            padding: 12px;
            background: #7511D9;
            color: white;
            border: none;
            border-radius: 50px;
            font-weight: bold;
            cursor: pointer;
            text-transform: uppercase;
            margin-top: 10px;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="form-container">
        <h1>NUEVA CLAVE</h1>
        <p style="color: #888; font-size: 0.8rem; text-align: center; margin-bottom: 20px;">Crea una contraseña que no olvides</p>

        <?php if($mensaje) echo $mensaje; ?>

        <?php if($mostrar_formulario): ?>
            <form action="restablecer.php" method="POST">
                <div class="form-group">
                    <label>Nueva Contraseña</label>
                    <input type="password" name="nueva_password" placeholder="Mínimo 8 caracteres" required minlength="8" autofocus>
                </div>

                <div class="form-group">
                    <label>Confirmar Contraseña</label>
                    <input type="password" name="confirmar_password" placeholder="Repite tu contraseña" required minlength="8">
                </div>
                
                <button type="submit" class="btn-primary">Actualizar Contraseña</button>
            </form>
        <?php else: ?>
            <div style="text-align: center; margin-top: 20px;">
                <a href="InicioSesion.php" class="btn-primary" style="text-decoration: none; display: inline-block;">Ir al Inicio de Sesión</a>
            </div>
        <?php endif; ?>
    </div>

    <div class="image-container">
        <a href="index.php">
            <img src="Imagenes/20006543503-removebg.png" alt="Xtreme Motos" class="logo-img" style="max-width: 400px; width: 100%;">
        </a>
    </div>
</div>

</body>
</html>