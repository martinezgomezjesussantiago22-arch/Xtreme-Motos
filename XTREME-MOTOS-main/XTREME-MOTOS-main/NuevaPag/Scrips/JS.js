/* Lógica del Carrusel (Vanilla JS) */
const slides = document.querySelectorAll('.slide');
const indicators = document.querySelectorAll('.dot');
let currentSlide = 0;
let isAnimating = false;
const intervalTime = 6000;
let slideInterval;

function updateSlides(direction = 'next') {
    if (isAnimating) return;
    isAnimating = true;

    const outgoingSlide = slides[currentSlide];

    if (direction === 'next') {
        currentSlide = (currentSlide + 1) % slides.length;
    } else if (direction === 'prev') {
        currentSlide = (currentSlide - 1 + slides.length) % slides.length;
    } else {
        currentSlide = direction;
    }

    const incomingSlide = slides[currentSlide];

    // Animación Salida
    outgoingSlide.classList.remove('active');
    outgoingSlide.classList.add('exit-up');

    // Animación Entrada
    incomingSlide.classList.remove('exit-up');

    // Timeout para permitir reflujo CSS
    setTimeout(() => {
        incomingSlide.classList.add('active');
    }, 50);

    // Indicadores
    indicators.forEach((ind, index) => {
        if (index === currentSlide) ind.classList.add('active');
        else ind.classList.remove('active');
    });

    setTimeout(() => {
        outgoingSlide.classList.remove('exit-up');
        isAnimating = false;
    }, 1000); // Igual a la duración de la transición CSS (1s)
}

function nextSlide() { updateSlides('next'); resetTimer(); }
function prevSlide() { updateSlides('prev'); resetTimer(); }
function goToSlide(index) {
    if (index === currentSlide) return;
    updateSlides(index);
    resetTimer();
}

function resetTimer() {
    clearInterval(slideInterval);
    slideInterval = setInterval(() => updateSlides('next'), intervalTime);
}

// Iniciar auto-play
slideInterval = setInterval(() => updateSlides('next'), intervalTime);

// Navbar Scroll
const navbar = document.getElementById('navbar');
window.addEventListener('scroll', () => {
    if (window.scrollY > 50) {
        navbar.classList.add('scrolled');
    } else {
        navbar.classList.remove('scrolled');
    }
});
/* --- LÓGICA DEL ASESOR DE EQUIPAMIENTO --- */
function getRecommendation() {
        // 1. Obtener valores
        var motoSelect = document.getElementById('moto-type');
        var styleSelect = document.getElementById('riding-style');
        
        var moto = motoSelect.value;
        var style = styleSelect.value;

        // 2. Validar que no estén vacíos
        if (moto === "" || style === "") {
            alert("⚠️ Por favor selecciona ambas opciones.");
            return;
        }

        // 3. MATRIZ DE IDs (Estos números deben existir en tu Base de Datos)
        // Mapa: [TIPO DE MOTO] -> [ESTILO] -> ID_PUBLICACION
        var mapa = {
            'sport': {
                'city': 1,       // ID 1: Sport Ciudad
                'highway': 2,    // ID 2: Sport Viaje
                'track': 3,      // ID 3: Sport Pista
                'adventure': 4   // ID 4: Sport Aventura
            },
            'cruiser': {
                'city': 5,       // ID 5: Cruiser Ciudad
                'highway': 6,    // ID 6: Cruiser Ruta
                'track': 7,      // ID 7: Cruiser Pista
                'adventure': 8   // ID 8: Cruiser Offroad
            },
            'offroad': {
                'city': 9,       // ID 9: Supermoto
                'highway': 10,   // ID 10: Dual Sport
                'track': 11,     // ID 11: Motocross
                'adventure': 12  // ID 12: Enduro
            },
            'scooter': {
                'city': 13,      // ID 13: Scooter Diario
                'highway': 14,   // ID 14: Maxi-Scooter
                'track': 15,     // ID 15: Scooter Racing
                'adventure': 16  // ID 16: Scooter Cross
            }
        };

        // 4. Buscar el ID Correcto
        var idDestino = 1; // Default por seguridad

        if (mapa[moto] && mapa[moto][style]) {
            idDestino = mapa[moto][style];
        } else {
            // Si eligen algo raro (ej: Scooter en Pista) y no está definido, va al 1
            console.log("Combinación no encontrada, usando default.");
        }

        // 5. REDIRECCIONAR
        // Esto cambia la URL enviando el ID específico al PHP
        window.location.href = 'recomendaciones-sport.php?id=' + idDestino;
    }
    