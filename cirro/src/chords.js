B=A.createBuffer(2,384e3,8e3)
for(let u=84;u--;){
let f=.00135*2**('AHOSV[FMSVX[JQTVY]ELQTV]FMSVX[HOQVX[AHOSV]'.charCodeAt(u>>1)/12),s=Math.sin,d=B.getChannelData(u%2)
for(let i=96e3;i--;){
let T=i+48e3*(u/12|0),v=f*T
d[T]+=(.032+.007*s(T/44e3+1))*s(i/30558)**2*(s(v)+.53*s(v*(.998+.003*(u%2)))+.26*s(2*v))
}}
