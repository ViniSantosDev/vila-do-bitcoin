import assert from 'node:assert/strict'
import {play} from '../main/resources/static/reino.js'

const finals = new Set()
function visit(history) {
    const state = play(history)
    assert.ok(state.stats.every(n => n >= 0 && n <= 100))
    if (state.ending) {
        finals.add(state.ending)
        assert.throws(() => play([...history,0]))
        return
    }
    assert.ok(history.length < 7)
    state.turn[2].forEach((_,i) => visit([...history,i]))
}
visit([])
assert.equal(finals.size,6)
assert.equal(play([0]).bread,4)
assert.equal(play([1]).bread,2)
assert.match(play([0,0,1,1]).report.news,/feira/)
assert.throws(() => play([3]))
console.log('Finais alcançados:', ...finals)
assert.equal(play([2,1,0,0,1,0,2]).ending,'Vila soberana')
assert.notEqual(play([2,1,0,0,1,0,0]).ending,'Vila soberana')
