import { lessons } from '../src/lessons.ts'
import { mkdir, writeFile, readFile } from 'node:fs/promises'
import { education } from '../src/education.ts'
import { eventView } from '../src/eventView.ts'
import { anatomy } from '../src/anatomy.ts'
import { gravityExperiment } from '../src/experiment.ts'
import { createHash } from 'node:crypto'
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const folder = new URL('../Shared/Content/', import.meta.url)
const file = new URL('catalog.json', folder)
const catalog = { es: education('es'), en: education('en') }
const diagrams = new URL('../Diagrams/', folder)
const checking = process.argv.includes('--check')
if (!checking) await mkdir(diagrams, { recursive: true })
for (const [lang, content] of Object.entries(catalog)) {
  for (const event of content.events) {
    const svg = eventView(event, lang)
    event.diagram = createHash('sha256').update(svg).digest('hex').slice(0, 20)
    event.diagramText = svg.match(/<desc[^>]*>(.*?)<\/desc>/)?.[1]
    const target = new URL(event.diagram + '.png', diagrams)
    if (checking) await readFile(target)
    else if (!(await readFile(target).catch(() => null))) {
      execFileSync('rsvg-convert', ['-w', '930', '-h', '522', '-o', fileURLToPath(target)], { input: svg })
    }
  }
}
const output = JSON.stringify({ ...catalog, anatomy, experiment: gravityExperiment, lessons }, null, 2) + '\n'
if (process.argv.includes('--check')) {
  if ((await readFile(file, 'utf8')) !== output) {
    throw new Error('Shared content changed. Run npm run native:catalog and commit the updated JSON.')
  }
} else {
  await mkdir(folder, { recursive: true })
  await writeFile(file, output)
}
