<?php
session_start();
include_once('Conexion.php'); 

$mensaje = '';
$paso = 1; 
$identificador_guardado = '';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    
    // ==========================================
    // PASO 1: ENVIAR EL CÓDIGO DE VERIFICACIÓN
    // ==========================================
    if (isset($_POST['enviar_codigo'])) {
        $identificador = trim($_POST['identificador']);
        
        if (!empty($identificador)) {
            // Buscamos al usuario por correo o teléfono
            $sql = "SELECT u.id_usuario, u.email, 
                           COALESCE(c.telefonoCli, e.telefonoEmp) as telefono_final
                    FROM usuario u
                    LEFT JOIN cliente c ON u.id_usuario = c.usuario_id
                    LEFT JOIN empleado e ON u.id_usuario = e.usuario_id
                    WHERE u.email = ? OR c.telefonoCli = ? OR e.telefonoEmp = ? LIMIT 1";

            $stmt = $conn->prepare($sql);
            $stmt->bind_param("sss", $identificador, $identificador, $identificador);
            $stmt->execute();
            $resultado = $stmt->get_result();
            $usuario = $resultado->fetch_assoc();

            if ($usuario) {
                // Generar código de 6 dígitos
                $codigo_verificacion = sprintf("%06d", mt_rand(1, 999999));
                $expira = date("Y-m-d H:i:s", strtotime('+15 minutes'));

                // Guardar en BD
                $update = $conn->prepare("UPDATE usuario SET reset_token = ?, reset_expira = ? WHERE id_usuario = ?");
                $update->bind_param("ssi", $codigo_verificacion, $expira, $usuario['id_usuario']);
                $update->execute();

                // Lógica de notificación personalizada
                if (filter_var($identificador, FILTER_VALIDATE_EMAIL)) {
                    // MÉTODO CORREO
                    $para = $usuario['email'];
                    $asunto = "Código de Recuperación - Xtreme Motos";
                    $mensaje_correo = "Hola. Tu código de recuperación es: $codigo_verificacion";
                    $cabeceras = "From: soporte@xtrememotos.com";
                    @mail($para, $asunto, $mensaje_correo, $cabeceras);

                    $mensaje = "<div class='alert-success' style='color: #4ade80; text-align:center; background: rgba(74, 222, 128, 0.1); padding: 10px; border-radius: 8px; margin-bottom:15px;'>
                                    Hemos enviado un código a tu correo: <strong>$para</strong>.
                                </div>";
                    $identificador_guardado = $para;
                } else {
                    // MÉTODO TELÉFONO
                    $tel = $usuario['telefono_final'];
                    $mensaje = "<div class='alert-success' style='color: #4ade80; text-align:center; background: rgba(74, 222, 128, 0.1); padding: 10px; border-radius: 8px; margin-bottom:15px;'>
                                    Hemos enviado un código por SMS al número: <strong>$tel</strong>.
                                </div>";
                    $identificador_guardado = $tel;
                }

                $paso = 2;
                $_SESSION['temp_email_reset'] = $usuario['email']; 
                
            } else {
                $mensaje = "<div class='alert-error' style='color: #ff4d4d; text-align:center; background: rgba(255, 77, 77, 0.1); padding: 10px; border-radius: 8px; margin-bottom:15px;'>
                                No encontramos una cuenta asociada a ese dato.
                            </div>";
            }
        }
    }

    // ==========================================
    // PASO 2: VERIFICAR EL CÓDIGO INGRESADO
    // ==========================================
    if (isset($_POST['verificar_codigo'])) {
        $codigo_ingresado = trim($_POST['codigo']);
        $correo_usuario = $_SESSION['temp_email_reset'] ?? ''; 
        $fecha_actual = date("Y-m-d H:i:s");

        // Recuperamos el identificador para mostrarlo de nuevo si falla
        $identificador_guardado = $_POST['identificador_visible'] ?? 'usuario';

        $sql = "SELECT id_usuario FROM usuario 
                WHERE email = ? AND reset_token = ? AND reset_expira > ? LIMIT 1";
        
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("sss", $correo_usuario, $codigo_ingresado, $fecha_actual);
        $stmt->execute();
        $resultado = $stmt->get_result();

        if ($resultado->num_rows > 0) {
            $usuario_valido = $resultado->fetch_assoc();
            $_SESSION['reset_usuario_id'] = $usuario_valido['id_usuario'];
            unset($_SESSION['temp_email_reset']); 
            header("Location: restablecer.php");
            exit();
        } else {
            $paso = 2; 
            $mensaje = "<div class='alert-error' style='color: #ff4d4d; text-align:center; background: rgba(255, 77, 77, 0.1); padding: 10px; border-radius: 8px; margin-bottom:15px;'>
                            Código incorrecto o expirado.
                        </div>";
        }
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recuperar Contraseña | Xtreme Motos</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="Estilos/EstiloLogin.css">
    <style>
        .input-code {
            font-size: 2rem;
            text-align: center;
            letter-spacing: 5px;
            font-weight: bold;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="form-container">
        <h1>RECUPERAR</h1>
        
        <?php if($mensaje) echo $mensaje; ?>

        <?php if ($paso == 1): ?>
            <p style="color: #888; font-size: 0.8rem; text-align: center; margin-bottom: 20px;">
                Selecciona el método de recuperación
            </p>

            <div class="method-selector" style="display:flex; gap:10px; margin-bottom: 20px;">
                <button type="button" id="btn-mail" class="method-btn active" onclick="toggleMethod('mail')" style="flex:1;">CORREO</button>
                <button type="button" id="btn-phone" class="method-btn" onclick="toggleMethod('phone')" style="flex:1;">TELÉFONO</button>
            </div>

            <form action="recuperar.php" method="POST">
                <div class="form-group">
                    <label id="label-identificador">Correo Electrónico</label>
                    <input type="text" name="identificador" id="input-identificador" placeholder="ejemplo@correo.com" required>
                </div>
                
                <button type="submit" name="enviar_codigo" class="btn-primary" style="width: 100%; padding: 12px; margin-top: 10px; cursor: pointer;">
                    Enviar Código
                </button>
            </form>

            <a href="https://wa.me/573194232502?text=Hola%20Xtreme%20Motos,%20olvidé%20mi%20correo%20de%20registro%20y%20necesito%20ayuda." 
                class="forgot-link" target="_blank" style="display:block; text-align:center; margin-top:20px; color:var(--neon-purple);">
                ¿Olvidaste el correo? Contactar a soporte
            </a>

        <?php elseif ($paso == 2): ?>
            <p style="color: #ccc; font-size: 0.9rem; text-align: center; margin-bottom: 20px;">
                Ingresa el código de 6 dígitos que enviamos a <strong><?php echo htmlspecialchars($identificador_guardado); ?></strong>
            </p>

            <form action="recuperar.php" method="POST">
                <input type="hidden" name="identificador_visible" value="<?php echo htmlspecialchars($identificador_guardado); ?>">
                
                <div class="form-group">
                    <label style="text-align:center; display:block;">Código de Verificación</label>
                    <input type="text" name="codigo" class="input-code" placeholder="000000" maxlength="6" pattern="\d{6}" required autofocus>
                </div>
                
                <button type="submit" name="verificar_codigo" class="btn-primary" style="width: 100%; padding: 12px; margin-top: 10px; cursor: pointer; background-color: #4ade80; color: black; font-weight: bold;">
                    Verificar y Continuar
                </button>
            </form>
            
            <a href="recuperar.php" style="display:block; text-align:center; margin-top:20px; color:#888; font-size: 0.8rem;">
                Volver a intentar / Cambiar correo
            </a>
        <?php endif; ?>

        <div class="register-link" style="text-align:center; margin-top:30px; border-top: 1px solid #333; padding-top:20px;">
            ¿Recordaste tu clave? <a href="InicioSesion.php" style="color:var(--neon-purple);">Inicia sesión aquí</a>
        </div>
    </div>

    <div class="image-container">
        <a href="index.php" title="Volver al inicio">
            <img src="Imagenes/20006543503-removebg.png" alt="Xtreme Motos" style="width: 100%; max-width: 400px;">
        </a>
    </div>
</div>

<script src="Scrips/JS_Recuperar.js"></script>

</body>
</html>