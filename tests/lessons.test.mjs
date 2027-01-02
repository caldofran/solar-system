import test from 'node:test'
import assert from 'node:assert/strict'
import { lessons } from '../src/lessons.ts'

test('Órbita scripts share stable keys, complete translations and scientific sources', () => {
  assert.deepEqual(lessons.map(item => item.id), ['solar.light.home', 'solar.moon.views', 'solar.rings.view'])
  for (const { es, en, version, sources } of lessons) {
    assert.equal(version, 1)
    assert.ok(sources.length && sources.every(url => url.startsWith('https://science.nasa.gov/')))
    const compare = (a, b) => {
      if (typeof a === 'string') {
        assert.ok(a.trim() && b.trim())
        return
      }
      assert.deepEqual(Object.keys(a).sort(), Object.keys(b).sort())
      for (const key of Object.keys(a)) compare(a[key], b[key])
    }
    compare(es, en)
  }
})
