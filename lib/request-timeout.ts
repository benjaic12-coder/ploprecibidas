export async function withRequestTimeout<T>(
 milliseconds:number,
 request:(signal:AbortSignal)=>Promise<T>,
 upstream?:AbortSignal,
):Promise<T>{
 const controller=new AbortController();
 const abort=()=>controller.abort();
 if(upstream?.aborted)abort();
 else upstream?.addEventListener('abort',abort,{once:true});
 const timer=setTimeout(abort,milliseconds);
 try{
  return await request(controller.signal);
 }finally{
  clearTimeout(timer);
  upstream?.removeEventListener('abort',abort);
 }
}
