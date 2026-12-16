async function sendCommand(action) {
    const status = document.getElementById('status');

    try {
        const response = await fetch('/api/' + action, {
            method: 'POST'
        });

        if (!response.ok) {
            throw new Error('HTTP ' + response.status);
        }

        const result = await response.json();
        status.textContent = result.message;

    } catch (error) {
        status.textContent = 'Communication error: ' + error.message;
    }
}