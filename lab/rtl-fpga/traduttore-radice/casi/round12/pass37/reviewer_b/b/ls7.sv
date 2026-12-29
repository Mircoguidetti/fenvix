// fp16 multiply-add pieces with real denormals, unique0, priority casez lzc
module ls7(input clk,input [15:0] a,b,output logic [15:0] p,output logic [4:0] fl);
 logic [21:0] m; logic signed [7:0] e; logic s; logic [10:0] ma,mb; logic [4:0] lz; logic [21:0] n; logic [21:0] dn; logic g,st,up; logic [10:0] fr; logic [15:0] res;
 always_comb begin ma={|a[14:10],a[9:0]}; mb={|b[14:10],b[9:0]}; m=ma*mb; s=a[15]^b[15];
  priority casez(m) 22'b1?????????????????????:lz=0; 22'b01????????????????????:lz=1; 22'b001???????????????????:lz=2; 22'b0001??????????????????:lz=3; 22'b00001?????????????????:lz=4; 22'b000001????????????????:lz=5; default:lz=6; endcase
  e=8'(a[14:10]==0?1:a[14:10])+8'(b[14:10]==0?1:b[14:10])-8'sd14-$signed({3'b0,lz}); n=m<<lz;
  dn = e<1 ? n>>(1-e) : n; st = |dn[9:0] | (e<1 && |(n & ((22'd1<<(1-e))-1))); g=dn[10]; up=g&(st|dn[11]); fr=dn[21:11]+up;
  if(&a[14:10]||&b[14:10]) res={s,5'h1f,(&a[14:10]&&|a[9:0])||(&b[14:10]&&|b[9:0])||~|a[14:0]||~|b[14:0],9'b0};
  else if(e>=31) res={s,5'h1f,10'b0}; else if(e<1) res={s,4'b0,fr}; else res={s,5'(e),10'b0}+16'(fr[9:0])+(16'(up&&fr==0)<<10); end
 always_ff @(posedge clk) begin p<=res; fl<={st,g,up,e<1,lz==6}; end
endmodule
