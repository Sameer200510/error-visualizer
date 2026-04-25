document.addEventListener('DOMContentLoaded', () => {
    const compileBtn = document.getElementById('compileBtn');
    const codeInput = document.getElementById('codeInput');
    const terminalOutput = document.getElementById('terminalOutput');
    const spinner = document.getElementById('spinner');
    const btnText = document.querySelector('.btn-text');
    
    const statusDot = document.getElementById('statusDot');
    const statusText = document.getElementById('statusText');

    compileBtn.addEventListener('click', async () => {
        const code = codeInput.value;

        // UI State: Compiling
        compileBtn.disabled = true;
        btnText.textContent = 'Compiling...';
        spinner.classList.remove('hidden');
        terminalOutput.innerHTML = '<span style="color: #94a3b8;">Initiating compiler engine...</span>\n';
        
        statusDot.className = 'dot compiling';
        statusText.textContent = 'Running';
        statusText.style.color = '#f59e0b';

        try {
            const response = await fetch('/compile', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify({ code })
            });

            const data = await response.json();

            // Simulate slight delay for dramatic effect
            setTimeout(() => {
                // UI State: Done
                compileBtn.disabled = false;
                btnText.textContent = 'Compile & Run';
                spinner.classList.add('hidden');

                if (data.error) {
                    terminalOutput.textContent = `Server Error: ${data.error}`;
                    setStatus('error');
                    return;
                }

                renderOutput(data.output);
                
            }, 600); // 600ms artificial delay to show loader

        } catch (err) {
            compileBtn.disabled = false;
            btnText.textContent = 'Compile & Run';
            spinner.classList.add('hidden');
            terminalOutput.textContent = `Network Error: Could not connect to the backend.\n${err.message}`;
            setStatus('error');
        }
    });

    function renderOutput(rawOutput) {
        // Output usually contains ANSI or raw text. We need to display it as is.
        terminalOutput.textContent = rawOutput;
        
        // Determine status based on output
        if (rawOutput.includes('Compilation failed with errors')) {
            setStatus('error');
            // Give errors a red hue, but keep the pointer ^ aligned
            terminalOutput.innerHTML = escapeHtml(rawOutput).replace(/Error \((.*?)\)/g, '<span style="color: #ef4444; font-weight: bold;">Error ($1)</span>');
        } else if (rawOutput.includes('success')) {
            setStatus('success');
            terminalOutput.style.color = '#34d399'; // Pure green
        } else {
            setStatus('success');
        }
    }

    function setStatus(type) {
        statusDot.className = `dot ${type}`;
        if (type === 'error') {
            statusText.textContent = 'Failed';
            statusText.style.color = 'var(--error)';
            terminalOutput.style.color = '#cbd5e1'; // Make standard text pale so red pops
        } else {
            statusText.textContent = 'Success';
            statusText.style.color = 'var(--success)';
            terminalOutput.style.color = '#34d399';
        }
    }

    function escapeHtml(unsafe) {
        return unsafe
             .replace(/&/g, "&amp;")
             .replace(/</g, "&lt;")
             .replace(/>/g, "&gt;")
             .replace(/"/g, "&quot;")
             .replace(/'/g, "&#039;");
    }
});
