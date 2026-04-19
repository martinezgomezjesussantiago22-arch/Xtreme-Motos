<?php
session_start();
include_once('Conexion.php');

if (!isset($_SESSION['user_id'])) {
    header("Location: InicioSesion.php");
    exit();
}

$id_usuario = $_SESSION['user_id'];
$mensaje = '';

// 1. CARGAR DATOS ACTUALES
$sql = "SELECT u.email, c.* FROM usuario u 
        LEFT JOIN cliente c ON u.id_usuario = c.usuario_id 
        WHERE u.id_usuario = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $id_usuario);
$stmt->execute();
$datos = $stmt->get_result()->fetch_assoc();

// 2. PROCESAR ACTUALIZACIÓN
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $doc      = trim($_POST['documento']);
    $dir      = trim($_POST['direccion']);
    $tel      = trim($_POST['telefono']);
    $nombre   = trim($_POST['nombre']);

    // Verificamos si el cliente ya existe en la tabla
    $check = $conn->prepare("SELECT id_cliente FROM cliente WHERE usuario_id = ?");
    $check->bind_param("i", $id_usuario);
    $check->execute();
    $existe = $check->get_result()->num_rows > 0;

    if ($existe) {
        // ACTUALIZAR (Nombres de columnas corregidos según tu DB)
        $sqlAction = "UPDATE cliente SET documento_identidadCli = ?, direccion_facturacion = ?, telefonoCli = ?, nombreCli = ? WHERE usuario_id = ?";
    } else {
        // INSERTAR (Nombres de columnas corregidos según tu DB)
        $sqlAction = "INSERT INTO cliente (documento_identidadCli, direccion_fact, telefonoCli, nombreCli, usuario_id) VALUES (?, ?, ?, ?, ?)";
    }

    $stmtAction = $conn->prepare($sqlAction);

    if (!$stmtAction) {
        die("Error en SQL: " . $conn->error); 
    }

    $stmtAction->bind_param("ssssi", $doc, $dir, $tel, $nombre, $id_usuario);

    if ($stmtAction->execute()) {
        $mensaje = "<div class='alert-success' style='color:#4ade80; background:rgba(74,222,128,0.1); padding:15px; border-radius:8px; text-align:center; margin-bottom:20px;'>¡Perfil actualizado correctamente!</div>";
        // Actualizar los datos en la variable para que se vean en el formulario
        $datos['documento_identidadCli'] = $doc;
        $datos['direccion_facturacionCli'] = $dir;
        $datos['telefonoCli'] = $tel;
        $datos['nombreCli'] = $nombre;
    } else {
        $mensaje = "<div class='alert-error' style='color:#ff4d4d; text-align:center;'>Error al guardar: " . $stmtAction->error . "</div>";
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mi Perfil | Xtreme Motos</title>
    <link rel="stylesheet" href="Estilos/EstiloLogin.css">
    <style>
        .form-group { margin-bottom: 15px; text-align: left; }
        label { color: #aaa; font-size: 0.8rem; display: block; margin-bottom: 5px; }
        input { width: 100%; padding: 10px; background: #222; border: 1px solid #444; color: white; border-radius: 5px; }
        .btn-neon { background: #7511D9; color: white; padding: 10px 20px; border: none; border-radius: 5px; cursor: pointer; width: 100%; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <div class="form-container">
            <h1>MIS DATOS</h1>
            <?php echo $mensaje; ?>
            
            <form action="Perfil.php" method="POST">
                <div class="form-group">
                    <label>Nombre Completo</label>
                    <input type="text" name="nombre" value="<?php echo htmlspecialchars($datos['nombreCli'] ?? ''); ?>" required>
                </div>
                <div class="form-group">
                    <label>Documento de Identidad</label>
                    <input type="text" name="documento" value="<?php echo htmlspecialchars($datos['documento_identidadCli'] ?? ''); ?>" required>
                </div>
                <div class="form-group">
                    <label>Teléfono</label>
                    <input type="text" name="telefono" value="<?php echo htmlspecialchars($datos['telefonoCli'] ?? ''); ?>" required>
                </div>
                <div class="form-group">
                    <label>Dirección de Facturación</label>
                    <input type="text" name="direccion" value="<?php echo htmlspecialchars($datos['direccion_facturacionCli'] ?? ''); ?>" required>
                </div>
                <button type="submit" class="btn-neon">ACTUALIZAR DATOS</button>
            </form>
            <br>
            <a href="index.php" style="color: #7511D9; text-decoration: none;">← Volver al Inicio</a>
        </div>
    </div>
</body>
</html>