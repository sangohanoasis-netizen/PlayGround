#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

run_timed() {
  echo "+ $*" >&2
  /usr/bin/time -p "$@"
}

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshots}"
run_timed mkdir -p "$CAPTURE_DIR"

RUNTIME="$HOME/.local/share/omgithub-playwright"
export DISPLAY="${DISPLAY:-:$(cat "$RUNTIME/display" 2>/dev/null || printf 0)}"

node <<'NODECODE'
import { createRequire } from 'node:module'
import { readFileSync, mkdirSync, statSync } from 'node:fs'
import { join } from 'node:path'

const runtime = join(process.env.HOME, '.local/share/omgithub-playwright')
const require = createRequire(join(runtime, 'package.json'))
const { chromium } = require('playwright')
const config = JSON.parse(readFileSync(join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json'), 'utf8'))
const url = process.env.CAPTURE_URL
const output = process.env.CAPTURE_DIR
mkdirSync(output, { recursive: true })

let browser
let exitCode = 0
try {
  try {
    browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 })
  } catch (error) {
    console.error(`Temporary browser infrastructure failure: ${error.message}`)
    process.exit(75)
  }

  for (const [name, width, height] of [['desktop', 1440, 900], ['mobile', 390, 844]]) {
    let page
    try {
      page = await browser.newPage({ viewport: { width, height } })
    } catch (error) {
      console.error(`Temporary browser infrastructure failure: ${error.message}`)
      process.exit(75)
    }
    const pageErrors = []
    page.on('pageerror', error => pageErrors.push(error.message))

    let response
    try {
      response = await page.goto(url, { waitUntil: 'networkidle', timeout: 45000 })
    } catch (error) {
      const transient = /timeout|net::|navigation|ERR_|socket|ECONN/i.test(error.message)
      console.error(`${transient ? 'Temporary navigation infrastructure failure' : 'Rendering defect'}: ${error.message}`)
      process.exit(transient ? 75 : 1)
    }

    if (!response) {
      console.error('Rendering defect: navigation returned no response')
      process.exit(1)
    }
    const status = response.status()
    if (status >= 400) {
      console.error(`Navigation HTTP ${status}`)
      process.exit([408, 429, 500, 502, 503, 504].includes(status) ? 75 : 1)
    }

    await page.locator('body').waitFor({ state: 'visible', timeout: 30000 })
    await page.waitForFunction(() => document.fonts.status === 'loaded', null, { timeout: 30000 }).catch(() => {})
    await page.waitForTimeout(1200)

    const path = join(output, `final-${name}.png`)
    await page.screenshot({ path, fullPage: true, timeout: 30000 })
    const bytes = statSync(path).size
    if (bytes < 1000) throw new Error(`Rendering defect: ${path} is only ${bytes} bytes`)
    if (pageErrors.length) throw new Error(`Rendering defect: ${pageErrors.join('; ')}`)
    console.log(`Captured ${name}: ${path} (${bytes} bytes)`)
    await page.close()
  }
} catch (error) {
  console.error(`Capture script/render defect: ${error.message}`)
  exitCode = 1
} finally {
  if (browser) {
    await browser.close().catch(error => {
      console.error(`Browser close failure: ${error.message}`)
      exitCode ||= 75
    })
  }
}
process.exitCode = exitCode
NODECODE
