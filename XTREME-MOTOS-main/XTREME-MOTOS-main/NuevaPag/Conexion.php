<?php
$servername = "localhost";  // El servidor local
$username   = "root";       // Usuario por defecto en XAMPP
$password   = "";           // Contraseña por defecto en XAMPP (vacía)
$dbname     = "xtreme"; // El nombre exacto de tu base de datos

// -----------------------------------------------------------
// CREAR LA CONEXIÓN (Estilo Orientado a Objetos - MySQLi)
// -----------------------------------------------------------
try {
    $conn = new mysqli($servername, $username, $password, $dbname);

    // Verificar si hubo error en la conexión física
    if ($conn->connect_error) {
        throw new Exception("Error de conexión: " . $conn->connect_error);
    }

    // -----------------------------------------------------------
    // CONFIGURACIÓN DE CARACTERES
    // Importante para que las tildes y la 'ñ' se vean bien
    // -----------------------------------------------------------
    $conn->set_charset("utf8mb4");

} catch (Exception $e) {
    // Si algo falla, detenemos todo y mostramos el error
    die("<h1>Error Crítico</h1><p>No se pudo conectar a la base de datos.</p><p>" . $e->getMessage() . "</p>");
}
?>