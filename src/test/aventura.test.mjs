import assert from 'node:assert/strict'
import {initial,items,path,goal,passable,count} from '../main/resources/static/aventura.js'

const s=initial()
assert.equal(goal(s)[0],'Lia')
for(const step of [0,1,2,3,4,5]){
  s.step=step
  for(const item of items(s)){
    const route=path(s,item.x,item.y)
    if(step<3 && item.x>9){
      assert.equal(route,null)
      continue
    }
    assert.ok(route,item.name)
    let previous=s
    for(const p of route){
      assert.equal(Math.abs(previous.x-p.x)+Math.abs(previous.y-p.y),1)
      assert.ok(passable(p.x,p.y,s))
      previous=p
    }
    assert.equal(previous.x,item.x)
    assert.equal(previous.y,item.y)
  }
}
for(const [step,resource,npc] of [[1,'Trigo','Lia'],[2,'Madeira','Bento'],[5,'Relíquia','Lia']]){
  s.step=step
  for(let n=0;n<3;n++){
    assert.equal(goal(s)[0],resource)
    s.taken.push(items(s).find(i=>i.name===resource).id)
  }
  assert.equal(count(s,resource),3)
  assert.equal(goal(s)[0],npc)
}
