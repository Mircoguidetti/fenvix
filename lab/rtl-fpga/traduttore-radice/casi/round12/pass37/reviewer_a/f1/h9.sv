module h9(input logic clk, input logic [1:0][15:0] a, b, output logic [31:0] y, output logic [15:0] bf);
 // bf16 mult + fma-lite, funzioni con struct
 typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t; typedef struct packed {logic s; logic [9:0] e; logic [15:0] m;} pr_t;
 function automatic pr_t mul(bf_t x, bf_t z); pr_t p; p.s=x.s^z.s; p.e=10'(x.e)+10'(z.e)-10'd127; p.m={1'b1,x.m}*{1'b1,z.m}; if (x.e==0||z.e==0) p='0; return p; endfunction
 function automatic bf_t rnd(pr_t p); logic [9:0] e; logic [7:0] m; logic g,st; {e,m,g,st}= p.m[15]?{p.e+10'd1,1'b0,p.m[14:8],p.m[7],|p.m[6:0]}:{p.e,1'b0,p.m[13:7],p.m[6],|p.m[5:0]}; m+=8'(g&(st|m[0])); if (m[7]) begin e++; m='0; end if ($signed(e)>=10'sd255) return {p.s,8'hff,7'h0}; if ($signed(e)<=0) return {p.s,15'h0}; return '{p.s,e[7:0],m[6:0]}; endfunction
 pr_t p[2]; always_ff @(posedge clk) begin for (int i=0;i<2;i++) p[i]<=mul(a[i],b[i]); y<={rnd(p[0]),rnd(p[1])}; bf<=16'(p[0].m[15:8]*p[1].m[15:8])>>p[0].e[3:0]; end
endmodule
