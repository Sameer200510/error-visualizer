const express = require('express');
const cors = require('cors');
const { exec } = require('child_process');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());
// Serve the static frontend files
app.use(express.static(path.join(__dirname, 'public')));

app.post('/compile', (req, res) => {
    const { code } = req.body;
    if (!code) {
        return res.status(400).json({ error: "No code provided." });
    }

    const tempFilePath = path.join(__dirname, 'temp.c');
    const isWindows = process.platform === "win32";
    const binaryName = isWindows ? 'compiler.exe' : 'compiler';
    const compilerPath = path.join(__dirname, '..', binaryName);

    // 1. Write the code to a temporary C file
    fs.writeFile(tempFilePath, code, (err) => {
        if (err) {
            return res.status(500).json({ error: "Failed to write temp file." });
        }

        // 2. Execute the compiler
        exec(`"${compilerPath}" "${tempFilePath}"`, (error, stdout, stderr) => {
            // Note: The execution might have error non-zero exit code if compilation fails (which is expected for our errors).
            // We want to return whatever stdout the compiler spits out!
            
            // Cleanup the temp file async
            fs.unlink(tempFilePath, () => {});

            // Compiler output usually goes to stdout in our design
            res.json({ output: stdout || stderr || "No output." });
        });
    });
});

app.listen(PORT, () => {
    console.log(`Server is running at http://localhost:${PORT}`);
});
