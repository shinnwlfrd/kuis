import { neon } from '@neondatabase/serverless';
import { createHmac, timingSafeEqual, createHash, randomBytes } from 'crypto';
export function db(){if(!process.env.DATABASE_URL) throw Error('DATABASE_URL belum dikonfigurasi');return neon(process.env.DATABASE_URL)}
export function sha(s:string){return createHash('sha256').update(s).digest('hex')}
export function token(){return randomBytes(32).toString('hex')}
function key(){const k=process.env.SESSION_SECRET;if(!k||k.length<32)throw Error('SESSION_SECRET minimal 32 karakter');return k}
export function session(){const exp=String(Date.now()+8*3600000);return exp+'.'+createHmac('sha256',key()).update(exp).digest('hex')}
export function isAdmin(req:Request){const cookie=req.headers.get('cookie')?.split('; ').find(x=>x.startsWith('admin_session='))?.slice(14);if(!cookie)return false;const [exp,sig]=cookie.split('.');if(!exp||!sig||!/^[a-f0-9]{64}$/.test(sig)||!/^\d+$/.test(exp)||Number(exp)<Date.now())return false;const expected=createHmac('sha256',key()).update(exp).digest();return timingSafeEqual(expected,Buffer.from(sig,'hex'))}
export function sameOrigin(req:Request){const origin=req.headers.get('origin');const host=req.headers.get('host');return !!origin && new URL(origin).host===host}
export function result(questions:any[],answers:Record<string,unknown>,grades:Record<string,number>,elapsed:number,duration:number){let total=0,pending=false;for(const q of questions){let fraction=0;if(q.kind==='multiple') fraction=answers[q.id]===q.correct?1:0;else if(grades[q.id]===undefined) pending=true;else fraction=grades[q.id]/100;total+=fraction}const accuracy=questions.length?total/questions.length:0;const speed=Math.max(0,1-elapsed/duration);return {score:Math.round(10000*accuracy*(.8+.2*speed))/100,pending}}
