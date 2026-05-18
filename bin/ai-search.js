const puppeteer = require('puppeteer-core');
const { exec } = require('child_process');

const CHROME_PATH = '/usr/bin/google-chrome-stable';
const PROFILE_NAME = 'Default';
const INACTIVITY_TIMEOUT_MS = 5 * 60 * 1000;

let inactivityTimer = null;

function resetInactivityTimer() {
    if (inactivityTimer) clearTimeout(inactivityTimer);
    inactivityTimer = setTimeout(() => {
        console.log('[Search] Inactivity timeout reached. Shutting down.');
        exec('systemctl --user stop v2t-search.service');
    }, INACTIVITY_TIMEOUT_MS);
}

async function notify(message, isPersistent = false) {
    const timeout = isPersistent ? 0 : 3000;
    exec(`notify-send -t ${timeout} "AI Voice Search" "${message}"`);
}

async function searchGoogle(query) {
    console.log(`[Search] Searching Google for: "${query}"`);
    const searchUrl = `https://www.google.com/search?q=${encodeURIComponent(query)}`;
    exec(`${CHROME_PATH} --profile-directory="${PROFILE_NAME}" "${searchUrl}"`);
}

(async () => {
    let browser;
    try {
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
            await notify(`Searching: ${text}`);
            await searchGoogle(text);
        });

        await page.exposeFunction('onLog', (msg) => console.log('[Browser]', msg));

        await page.evaluate(() => {
            const recognition = new (window.SpeechRecognition || window.webkitSpeechRecognition)();
            recognition.continuous = true;
            recognition.interimResults = false;
            recognition.lang = 'en-US';

            recognition.onresult = (event) => {
                for (let i = event.resultIndex; i < event.results.length; ++i) {
                    if (event.results[i].isFinal) {
                        window.onFinalResult(event.results[i][0].transcript);
                    }
                }
            };

            recognition.onerror = (event) => { window.onLog('Recognition Error: ' + event.error); };
            recognition.onend = () => { recognition.start(); };
            recognition.start();
        });

        await notify("SEARCH ACTIVE (Ctrl+Alt+S to stop)", true);
        resetInactivityTimer();

    } catch (error) {
        console.error('[Search] Launch error:', error);
        if (browser) await browser.close();
        process.exit(1);
    }

    const cleanup = async () => {
        if (browser) await browser.close();
        exec('pkill notify-send'); 
        await notify("AI Search Stopped", false);
        process.exit(0);
    };

    process.on('SIGINT', cleanup);
    process.on('SIGTERM', cleanup);
})();
