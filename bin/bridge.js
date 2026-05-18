const puppeteer = require('puppeteer-core');
const { exec, execSync } = require('child_process');

const CHROME_PATH = '/usr/bin/google-chrome-stable';
const INACTIVITY_TIMEOUT_MS = 5 * 60 * 1000; // 5 minutes safety shutoff

let activeWindowId = null;
let inactivityTimer = null;

function getActiveWindow() {
    try {
        return execSync('xdotool getactivewindow').toString().trim();
    } catch (e) {
        return null;
    }
}

async function typeText(text) {
    const currentWindow = getActiveWindow();
    
    // 1. Focus-Lock Check
    if (activeWindowId && currentWindow !== activeWindowId) {
        console.log(`[V2T] Focus shifted from ${activeWindowId} to ${currentWindow}. Holding text.`);
        exec(`notify-send -t 3000 "Voice to Text" "Focus shifted. Text held for safety."`);
        return;
    }

    console.log(`[V2T] Typing: "${text}"`);
    const escapedText = text.replace(/'/g, "'\\''");
    return new Promise((resolve) => {
        // 2. Advanced Modifier Clearing & Delay
        setTimeout(() => {
            exec(`xdotool type --clearmodifiers --delay 12 '${escapedText}'`, (error) => {
                if (error) console.error('[V2T] xdotool error:', error);
                resolve();
            });
        }, 150);
    });
}

function resetInactivityTimer() {
    if (inactivityTimer) clearTimeout(inactivityTimer);
    inactivityTimer = setTimeout(() => {
        console.log('[V2T] Inactivity timeout reached. Shutting down.');
        exec('systemctl --user stop v2t-bridge.service');
    }, INACTIVITY_TIMEOUT_MS);
}

async function notify(message, isPersistent = false) {
    const timeout = isPersistent ? 0 : 3000;
    exec(`notify-send -t ${timeout} "Voice to Text" "${message}"`);
}

(async () => {
    let browser;
    try {
        // Record focus at start
        activeWindowId = getActiveWindow();
        console.log(`[V2T] Focus locked to window: ${activeWindowId}`);

        browser = await puppeteer.launch({
            executablePath: CHROME_PATH,
            headless: true,
            args: [
                '--use-fake-ui-for-media-stream',
                '--no-sandbox',
                '--disable-setuid-sandbox'
            ]
        });

        const page = await browser.newPage();
        
        await page.exposeFunction('onFinalResult', async (text) => {
            resetInactivityTimer();
            await typeText(text + ' ');
        });

        await page.exposeFunction('onLog', (msg) => console.log('[Browser]', msg));

        // 3. Silence Detection Logic inside the page
        await page.evaluate(() => {
            const recognition = new (window.SpeechRecognition || window.webkitSpeechRecognition)();
            recognition.continuous = true;
            recognition.interimResults = false;
            recognition.lang = 'en-US';

            // Audio level detection (Simplified)
            let lastAudioLevel = 0;
            try {
                const audioCtx = new AudioContext();
                const stream = navigator.mediaDevices.getUserMedia({ audio: true }).then(s => {
                    const source = audioCtx.createMediaStreamSource(s);
                    const analyser = audioCtx.createAnalyser();
                    source.connect(analyser);
                    const data = new Uint8Array(analyser.frequencyBinCount);
                    setInterval(() => {
                        analyser.getByteFrequencyData(data);
                        let sum = 0;
                        for(let i=0; i<data.length; i++) sum += data[i];
                        if (sum === 0 && recognition.active) {
                            // Could notify bridge here if needed
                        }
                    }, 1000);
                });
            } catch(e) {}

            recognition.onresult = (event) => {
                for (let i = event.resultIndex; i < event.results.length; ++i) {
                    if (event.results[i].isFinal) {
                        window.onFinalResult(event.results[i][0].transcript);
                    }
                }
            };

            recognition.onstart = () => { window.onLog('Mic is now active'); };
            recognition.onerror = (event) => { window.onLog('Recognition Error: ' + event.error); };
            recognition.onend = () => { recognition.start(); };

            recognition.start();
        });

        await notify("LISTENING... (Ctrl+F1 to stop)", true);
        resetInactivityTimer();

    } catch (error) {
        console.error('[V2T] Launch error:', error);
        if (browser) await browser.close();
        process.exit(1);
    }

    const cleanup = async () => {
        if (browser) await browser.close();
        exec('pkill notify-send'); 
        await notify("Stopped", false);
        process.exit(0);
    };

    process.on('SIGINT', cleanup);
    process.on('SIGTERM', cleanup);
})();
