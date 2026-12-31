(function(root){
"use strict";
function occupancy(parcels,capacities){return Object.entries(capacities).map(([zone,capacity])=>{const used=parcels.filter(p=>p.zone===zone&&p.status==="Awaiting").length,percent=used/capacity*100;return {zone,capacity,used,available:capacity-used,percent,level:percent>=100?"Full":percent>=75?"Warning":"Normal"};});}
function awaitingOnly(parcels,on){return on?parcels.filter(p=>p.status==="Awaiting"):parcels;}
const api={occupancy,awaitingOnly};if(typeof module!=="undefined"&&module.exports)module.exports=api;else root.Occupancy=api;
})(typeof globalThis!=="undefined"?globalThis:this);
