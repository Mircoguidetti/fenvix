module k2(input logic clk,rst_n, input logic [31:0] d, input logic v, input logic [1:0] inj, output logic [38:0] enc, output logic [31:0] dec, output logic [1:0] err);
 function automatic logic [6:0] par(input logic [31:0] x); logic [6:0] p; p='0; for (int i=0,k=3;i<32;i++) begin if ((k&(k-1))==0) k++; for (int b=0;b<6;b++) if (k[b]) p[b]^=x[i]; k++; end p[6]=^{x,p[5:0]}; return p; endfunction
 logic [38:0] r; logic [6:0] s; always_ff @(posedge clk or negedge rst_n) if(!rst_n) r<='0; else if(v) r<={par(d),d}^(39'(inj)<<d[4:0]); assign enc=r; assign s=par(r[31:0])^r[38:32];
 always_comb begin dec=r[31:0]; for (int i=0,k=3;i<32;i++) begin if ((k&(k-1))==0) k++; if (s[5:0]==6'(k)&&(^r)) dec[i]=!r[i]; k++; end err={!(^r)&&s!=0,^r}; end
endmodule
