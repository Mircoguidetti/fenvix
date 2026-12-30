// top r1a
// top r1b
// top r1c
// top r1d
// top r1e
// top r1f
// top r1g
// top r1h
// top r1i
// quantised formats and wide fixed point
module r1a(input logic clk, input logic signed [7:0] x, input logic [7:0] zp, input logic signed [31:0] mul, input logic [4:0] sh, input logic signed [31:0] acc, output logic [7:0] q, output logic signed [31:0] hi); // gemmlowp requantisation
 logic signed [63:0] p; logic signed [31:0] h,r; logic [31:0] msk,rem,thr; always_comb begin p=acc*mul; p=64'(acc)*64'(mul); h=32'((p+(p>=0?64'sd1<<30:64'sd1-(64'sd1<<30)))>>>31); if (acc==32'sh80000000&&mul==32'sh80000000) h=32'sh7fffffff; msk=(32'd1<<sh)-1; rem=h&msk; thr=(msk>>1)+(h<0); r=(h>>>sh)+(rem>thr); end
 always_ff @(posedge clk) begin automatic logic signed [31:0] t=r+$signed({1'b0,zp})+x; q<= t<0?0:t>255?255:t[7:0]; hi<=h; end endmodule
module r1b(input logic clk, input logic [3:0][7:0] a, input logic [1:0] m, output logic signed [3:0][11:0] y); // mixed sign lanes with a real 2's complement twist
 always_ff @(posedge clk) for (int i=0;i<4;i++) case (m) 0: y[i]<=$signed(a[i])*3'sd3; 1: y[i]<=a[i]*3'sd3; 2: y[i]<=$signed(a[i])>>>i; default: y[i]<=-a[i]; endcase endmodule
module r1c(input logic clk, input logic [7:0] f, input logic [2:0] k, output logic [15:0] h, output logic nan); // fp8 e4m3 to fp16, subnormals through a loop
 logic s; logic [3:0] e; logic [2:0] m; assign {s,e,m}=f; always_comb begin nan=&f[6:0]; h={s,15'b0}; if (e!=0) h[14:0]={5'(e)+5'd8,m,7'b0}; else for (int i=2;i>=0;i--) if (m[i]) begin h[14:10]=5'(6+i); h[9:0]=10'({m,7'b0}<<(3-i)); break; end if (nan) h='1; end endmodule
module r1d(input logic clk, input logic signed [15:0] x, output logic [15:0] y); // reciprocal by newton with a table in a localparam from a constant function
 typedef logic [7:0] tab [32]; function automatic tab mk(); for (int i=0;i<32;i++) mk[i]=8'((512*64/(64+2*i+1)+1)/2); endfunction localparam tab T=mk(); logic [7:0] s0; logic [23:0] t; logic [31:0] u; logic [15:0] r; always_ff @(posedge clk) begin s0<=T[x[14:10]]; r<={1'b1,x[14:0]}; t<=(24'h20000-((s0*r)>>7)); u<=s0*t; y<=u[23:8]; end endmodule
module r1e(input logic clk,rst_n,v,l, input logic [7:0] x, output logic [39:0] a, output logic [4:0] ex); // kulisch like accumulator with a shift by the exponent
 wire [2:0] e=x[6:4]; wire signed [5:0] m={x[7],1'b0,x[3:0]}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) a<=0; else if (v) a<=(l?40'd0:a)+(40'(signed'(m))<<<(e*4)); always_comb begin ex=0; for (int i=0;i<39;i++) if (a[i]!=a[39]) ex=5'(i>>1); end endmodule
module r1f(input logic clk, input logic signed [11:0] x, output logic signed [7:0] y, output logic signed [15:0] s); // piecewise tanh with segments in a struct table
 typedef struct packed {logic signed [11:0] lo; logic signed [7:0] k; logic signed [7:0] b;} sg; localparam sg [0:3] S='{'{12'sd0,8'sd60,8'sd0},'{12'sd256,8'sd40,8'sd20},'{12'sd700,8'sd12,8'sd70},'{12'sd1500,8'sd0,8'sd127}}; logic signed [11:0] a; logic [1:0] i; assign a=x<0?-x:x; always_comb begin i=0; foreach (S[j]) if (a>=S[j].lo) i=2'(j); end
 wire signed [19:0] p=S[i].k*(a-S[i].lo); always_ff @(posedge clk) begin automatic logic signed [15:0] t=16'(p>>>8)+S[i].b; s<=t; y<=8'(x<0?-t:t); end endmodule
module r1g #(parameter W=130)(input logic clk, input logic signed [W-1:0] a,b, input logic [7:0] n, output logic signed [W-1:0] s,r,m, output logic lt,ge, output logic [2*W-1:0] c); always_ff @(posedge clk) begin s<=(a+b)>>>1; r<=a>>>n; m<=a[64:0]*b[W-1-:65]; lt<=a<b; ge<=a>=-b; c<={a,b}-{b,a}; end endmodule
module r1h(input logic clk, input logic [6:0] p, input logic [31:0] w, output logic [127:0] o, output logic [15:0] z); // posit like regime decoding, wide insertion
 always_ff @(posedge clk) begin automatic int k=0; for (int i=5;i>=0;i--) begin if (p[i]==p[6]) k++; else break; end z<=16'(p[6]?k-1:-k); o<=(o&~(128'hffff_ffff<<p))|(128'(w)<<p); end endmodule
module r1i(input logic clk, input logic [1:0] rm, input logic [23:0] v, output logic [15:0] y, output logic of,ix); // rounding modes with an enum in a function with an output
 typedef enum logic [1:0] {RNE,RTZ,RUP,RDN} rm_t; function automatic logic [16:0] rnd(input logic [23:0] v, input rm_t m, output logic ix); logic g,s; g=v[7]; s=|v[6:0]; ix=g|s; case (m) RNE: rnd=v[23:8]+(g&(s|v[8])); RTZ: rnd=v[23:8]; RUP: rnd=v[23:8]+(ix); RDN: rnd={1'b0,v[23:8]}; endcase endfunction always_ff @(posedge clk) begin logic x; {of,y}<=rnd(v,rm_t'(rm),x); ix<=x; end endmodule
