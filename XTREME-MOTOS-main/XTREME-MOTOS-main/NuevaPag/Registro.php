<?php
session_start(); 
include_once('Conexion.php'); 

$nombre = $apellido = $email = $contrasena = $confirmar_contrasena = "";
$errores = [];

if ($_SERVER["REQUEST_METHOD"] == "POST") {

    // 1. Sanitizar
    $nombre = trim($_POST["nombre"] ?? "");
    $apellido = trim($_POST["apellido"] ?? "");
    $email = trim($_POST["email"] ?? "");
    $contrasena = trim($_POST["contrasena"] ?? "");
    $confirmar_contrasena = trim($_POST["confirmar_contrasena"] ?? ""); 
    $terminos = $_POST["terminos"] ?? ""; 

    // 2. Validaciones
    if (empty($nombre)) $errores[] = "El nombre es obligatorio.";
    if (empty($apellido)) $errores[] = "El apellido es obligatorio.";
    if (empty($email)) $errores[] = "El correo es obligatorio.";
    elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) $errores[] = "Correo inválido.";
    if (empty($contrasena)) $errores[] = "La contraseña es obligatoria.";
    if ($contrasena !== $confirmar_contrasena) $errores[] = "Las contraseñas no coinciden.";
    
    // Validación Checkbox (Sin 'required' en HTML, validado aquí)
    if (empty($terminos)) {
        $errores[] = "Debes aceptar los términos y condiciones.";
    }

    // 3. PROCESO DE REGISTRO
    if (empty($errores)) {
        
        $conn->begin_transaction();

        try {
            // PASO 1: USUARIO
            $hash = password_hash($contrasena, PASSWORD_DEFAULT);
            $rol_defecto = 'Cliente'; 

            $sqlUsuario = "INSERT INTO Usuario (email, contrasena, rol) VALUES (?, ?, ?)";
            
            // --- AQUÍ ESTABA EL ERROR: AGREGAMOS VERIFICACIÓN ---
            $stmtUser = $conn->prepare($sqlUsuario);
            if ($stmtUser === false) {
                // Esto te dirá exactamente qué pasa en la BD
                throw new Exception("Error SQL al preparar Usuario: " . $conn->error);
            }
            
            $stmtUser->bind_param("sss", $email, $hash, $rol_defecto);
            if (!$stmtUser->execute()) {
                throw new Exception("Error al ejecutar inserción Usuario: " . $stmtUser->error);
            }
            
            $id_nuevo_usuario = $conn->insert_id;
            $stmtUser->close();

            // PASO 2: CLIENTE
            $sqlCliente = "INSERT INTO Cliente (nombreCli, apellidoCli, usuario_id) VALUES (?, ?, ?)";
            
            $stmtCliente = $conn->prepare($sqlCliente);
            if ($stmtCliente === false) {
                throw new Exception("Error SQL al preparar Cliente: " . $conn->error);
            }

            $stmtCliente->bind_param("ssi", $nombre, $apellido, $id_nuevo_usuario);
            if (!$stmtCliente->execute()) {
                throw new Exception("Error al ejecutar inserción Cliente: " . $stmtCliente->error);
            }
            $stmtCliente->close();

            $conn->commit();

            $_SESSION['mensaje'] = "¡Cuenta creada con éxito! Inicia sesión.";
            header("Location: InicioSesion.php");
            exit;

        } catch (mysqli_sql_exception $e) {
            $conn->rollback(); 
            if ($e->getCode() == 1062) { 
                $errores[] = "El correo ya está registrado.";
            } else {
                $errores[] = "Error BD: " . $e->getMessage();
            }
        } catch (Exception $e) {
            $conn->rollback();
            // Esto mostrará el error específico en la pantalla roja
            $errores[] = "Error Crítico: " . $e->getMessage();
        }
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registro | Xtreme Motos</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="Estilos/EstiloLogin.css">
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h1>Crear Cuenta</h1>
            
            <?php if (!empty($errores)): ?>
                <div class="error" style="background-color: #ffdddd; color: #a00; padding: 10px; border-radius: 5px; margin-bottom: 15px;">
                    <?php foreach ($errores as $error): ?>
                        <p style='margin:0; font-size: 0.9rem;'>• <?= $error ?></p>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>

            <form method="post" action="">
                
                <div class="form-group">
                    <label for="nombre">Nombre *</label>
                    <input type="text" id="nombre" name="nombre" value="<?= htmlspecialchars($nombre) ?>" required>
                </div>
                
                <div class="form-group">
                    <label for="apellido">Apellido *</label>
                    <input type="text" id="apellido" name="apellido" value="<?= htmlspecialchars($apellido) ?>" required>
                </div>
                
                <div class="form-group">
                    <label for="email">Email *</label>
                    <input type="email" id="email" name="email" value="<?= htmlspecialchars($email) ?>" required>
                </div>
                
                <div class="form-group">
                    <label for="contrasena">Contraseña *</label>
                    <div class="password-wrapper">
                        <input type="password" id="contrasena" name="contrasena" required>
                        <button type="button" class="toggle-password" onclick="togglePassword()">
                            <svg id="eye-icon" class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                        </button>
                    </div>
                </div>

                <div class="form-group">
                    <label for="confirmar_contrasena">Confirmar Contraseña *</label>
                    <div class="password-wrapper">
                        <input type="password" id="confirmar_contrasena" name="confirmar_contrasena" required>
                        <button type="button" class="toggle-password" onclick="toggleConfirmPassword()">
                            <svg id="eye-icon-confirm" class="icon-eye" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                        </button>
                    </div>
                </div>

                <div class="checkbox-container">
                    <label class="custom-checkbox-label">
                        <input type="checkbox" id="terminos" name="terminos"> 
                        <span class="checkmark"></span>
                        <span class="label-text">Acepto los <a href="Terminos.php" target="_blank" style="color: #7511D9; font-weight: bold;">TÉRMINOS Y CONDICIONES</a></span>
                    </label>
                </div>

                <button type="submit" class="btn-login">Registrarse</button>
                
                <div class="register-link">
                    ¿Ya tienes una cuenta? <a href="InicioSesion.php">¡Inicia sesión ahora!</a>
                </div>
            </form>
        </div>
        
        <div class="image-container">
            <a href="index.php"><img src="Imagenes/20006543503-removebg.png" alt="Logo Xtreme Motos"></a>
        </div>
    </div>

    <script src="Scrips/JS_Registro.js"></script>

</body>
</html>