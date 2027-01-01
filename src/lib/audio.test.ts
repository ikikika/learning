import { expect, test } from 'vitest'
import { mixToMono } from './audio'

test('averages channels into mono', () => {
  const mono = mixToMono([new Float32Array([1, -1]), new Float32Array([0, -0.5])])
  expect(Array.from(mono)).toEqual([0.5, -0.75])
})
