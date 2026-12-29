import {withRequestTimeout} from './request-timeout.ts';

export type DateCapacity='available'|'full'|'blocked';
export type DateCapacityState=DateCapacity|'empty'|'urgent'|'too-soon'|'loading'|'error';

export async function checkDateCapacity(date:string,signal?:AbortSignal,timeout=10000):Promise<DateCapacity>{
 return withRequestTimeout(timeout,async requestSignal=>{
  const query=new URLSearchParams({date});
  const response=await fetch('/api/availability?'+query,{cache:'no-store',signal:requestSignal});
  if(!response.ok)throw Error('No pudimos comprobar el cupo.');
  const result=await response.json() as {requiresApproval?:boolean;blocked?:boolean};
  if(typeof result?.requiresApproval!=='boolean')throw Error('No pudimos leer el cupo.');
  if(result.blocked)return 'blocked';
  return result.requiresApproval?'full':'available';
 },signal);
}
