const test=require("node:test"),assert=require("node:assert/strict");
const {capacities,initialParcels,filterParcels,registerParcel,toggleCollection}=require("../site/parcels.js");
const {occupancy,awaitingOnly}=require("../site/occupancy.js");
const box={label:"Notebook box",zone:"Zone A",type:"Box"};
const a=p=>occupancy(p,capacities)[0];
test("normal, 75% warning and full boundaries",()=>{let p=initialParcels();assert.deepEqual([a(p).percent,a(p).level],[50,"Normal"]);p=registerParcel(p,box);assert.deepEqual([a(p).percent,a(p).level],[75,"Warning"]);p=registerParcel(p,box);assert.deepEqual([a(p).available,a(p).level],[0,"Full"]);});
test("awaiting-only combines with zone and search",()=>{const f=filterParcels(initialParcels(),"Zone B","Document");assert.deepEqual(awaitingOnly(f,true).map(p=>p.id),["P103"]);assert.equal(awaitingOnly(f,false).length,2);});
test("occupancy follows register, collect and undo",()=>{let p=registerParcel(initialParcels(),box);p=toggleCollection(p,"P107");assert.equal(a(p).used,2);p=toggleCollection(p,"P107");assert.equal(a(p).used,3);});
