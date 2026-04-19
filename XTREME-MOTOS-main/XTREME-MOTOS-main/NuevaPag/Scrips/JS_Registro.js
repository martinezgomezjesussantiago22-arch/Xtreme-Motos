// Abrir modal
function abrirModal(e) {
    e.preventDefault();
    document.getElementById('modalTerminos').classList.add('show');
}

// Cerrar modal
function cerrarModal() {
    document.getElementById('modalTerminos').classList.remove('show');
}

// Cerrar modal al hacer clic fuera
window.onclick = function(event) {
    const modal = document.getElementById('modalTerminos');
    if (event.target === modal) {
        cerrarModal();
    }
};

// Mostrar/Ocultar contraseña
function togglePassword() {
    const input = document.getElementById('contraseña');
    const iconOn = document.getElementById('eye-icon');
    const iconOff = document.getElementById('eye-off-icon');

    if (input.type === 'password') {
        input.type = 'text';
        iconOn.classList.add('hidden');
        iconOff.classList.remove('hidden');
    } else {
        input.type = 'password';
        iconOn.classList.remove('hidden');
        iconOff.classList.add('hidden');
    }
}

function togglePassword() {
            var input = document.getElementById("contrasena");
            if (input.type === "password") {
                input.type = "text";
            } else {
                input.type = "password";
            }
        }

        function toggleConfirmPassword() {
            var input = document.getElementById("confirmar_contrasena");
            if (input.type === "password") {
                input.type = "text";
            } else {
                input.type = "password";
            }
        }