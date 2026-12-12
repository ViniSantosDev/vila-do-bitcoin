import assert from 'node:assert/strict'
import {newFarm,act,ready,capacity,farmPlaces,events,proceeds} from '../main/resources/static/safra.js'
import {path} from '../main/resources/static/aventura.js'
const s=newFarm()
for(const p of farmPlaces)assert.ok(path(s,p.x,p.y))
act(s,'plant',0)
act(s,'pumpkin',1)
act(s,'water',0)
act(s,'work')
act(s,'save')
assert.equal(s.sats,100)
act(s,'sleep',null,()=>0)
assert.equal(s.event,'mint')
assert.equal(s.scale,2)
assert.equal(s.coins,7)
assert.equal(s.sats,100)
assert.ok(ready(s.beds[0]))
assert.equal(s.beds[1].growth,0)
act(s,'harvest',0)
act(s,'sell')
assert.equal(s.coins,19)
for(let i=0;i<2;i++){
  act(s,'water',1)
  act(s,'sleep',null,()=>.99)
}
assert.ok(ready(s.beds[1]))
for(const [i,event] of Object.keys(events).entries()){
  const f=newFarm()
  f.food=[1,1]
  act(f,'sleep',null,()=>(i+.1)/6)
  assert.equal(f.event,event)
  if(event==='toll')assert.equal(proceeds(f),5)
  if(event==='fair')assert.equal(proceeds(f),16)
  if(f.pending){
    const copy=structuredClone(f)
    act(copy,'serve')
    assert.equal(copy.pending,false)
    assert.equal(copy.energy,4)
    act(f,'sleep',null,()=>0)
    if(event==='tax')assert.equal(f.coins,9)
    if(event==='store')assert.deepEqual(f.food,[0,1])
  }
}
const long=newFarm()
for(let i=0;i<120;i++){
  while(long.energy>=2)act(long,'work')
  act(long,'build')
  if(long.house===3 && long.sats<1000)act(long,'save')
  act(long,'sleep',null,()=>((i*37)%100)/100)
  assert.ok(long.coins>=0 && long.energy===capacity(long))
}
assert.equal(long.house,3)
assert.equal(long.sats,1000)
assert.equal(long.log.length,7)
