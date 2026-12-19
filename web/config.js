const form = document.getElementById('configForm');
const status = document.getElementById('status');
const saveButton = document.getElementById('saveButton');

const fields = [
    'openPosition',
    'closePosition',
    'servoMinUs',
    'servoMaxUs',
    'stepInterval'
];


async function loadConfiguration() {
    try {
        const response = await fetch('/api/config', {
            cache: 'no-store'
        });

        if (!response.ok) {
            throw new Error('HTTP ' + response.status);
        }

        const config = await response.json();

        fields.forEach(field => {
            document.getElementById(field).value = config[field];
        });

        document.getElementById('reverseDirection').checked =
            config.reverseDirection;

        status.textContent = 'Configuration loaded';
        saveButton.disabled = false;

    } catch (error) {
        status.textContent = 'Unable to load configuration: ' +
            error.message;
    }
}


form.addEventListener('submit', async function(event) {
    event.preventDefault();

    saveButton.disabled = true;
    status.textContent = 'Saving configuration...';

    const data = new URLSearchParams();

    fields.forEach(field => {
        data.set(field, document.getElementById(field).value);
    });

    data.set(
        'reverseDirection',
        document.getElementById('reverseDirection').checked
            ? '1'
            : '0'
    );

    try {
        const response = await fetch('/api/config', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded'
            },
            body: data
        });

        const result = await response.json();

        if (!response.ok || !result.success) {
            throw new Error(result.message || 'Save failed');
        }

        status.textContent = result.message;

    } catch (error) {
        status.textContent = 'Error: ' + error.message;

    } finally {
        saveButton.disabled = false;
    }
});


loadConfiguration();