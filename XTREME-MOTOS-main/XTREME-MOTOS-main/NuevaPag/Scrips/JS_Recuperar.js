function toggleMethod(method) {
    const label = document.getElementById('label-identificador');
    const input = document.getElementById('input-identificador');
    const btnMail = document.getElementById('btn-mail');
    const btnPhone = document.getElementById('btn-phone');

    if (method === 'mail') {
        label.innerText = 'Correo Electrónico';
        input.placeholder = 'ejemplo@correo.com';
        input.type = 'email';
        btnMail.classList.add('active');
        btnPhone.classList.remove('active');
    } else {
        label.innerText = 'Número de Teléfono';
        input.placeholder = '3001234567';
        input.type = 'tel';
        btnPhone.classList.add('active');
        btnMail.classList.remove('active');
    }
}