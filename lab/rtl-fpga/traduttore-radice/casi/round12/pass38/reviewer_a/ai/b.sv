module ksa(input logic clk, input logic [15:0] a,b, input logic ci, output logic [16:0] s); // Kogge-Stone in arrays
 logic [15:0] g[0:4], p[0:4]; assign g[0]=a&b; assign p[0]=a^b;
 for(genvar l=0;l<4;l++) for(genvar i=0;i<16;i++) if(i>=(1<<l)) begin assign g[l+1][i]=g[l][i]|(p[l][i]&g[l][i-(1<<l)]); assign p[l+1][i]=p[l][i]&p[l][i-(1<<l)]; end else begin assign g[l+1][i]=g[l][i]; assign p[l+1][i]=p[l][i]; end
 wire [15:0] c = g[4] | (p[4] & {16{ci}}); always_ff @(posedge clk) s <= {c[15], p[0]^{c[14:0],ci}};
endmodule
module rdy(input logic clk, rst, input logic [7:0] d, input logic v, r, output logic rd, vo, output logic [7:0] q); // ready chain backward, valid chain forward in vectors
 logic [4:0] vv, rr; logic [7:0] dd[0:4]; assign vv[0]=v; assign dd[0]=d; assign rr[4]=r;
 for(genvar i=0;i<4;i++) begin assign rr[i]=rr[i+1]|~vv[i+1]; always_ff @(posedge clk) if(rst) vv[i+1]<=0; else if(rr[i]) begin vv[i+1]<=vv[i]; dd[i+1]<=dd[i]+8'(i); end end
 assign rd=rr[0]; assign vo=vv[4]; assign q=dd[4]; endmodule
module cordic(input logic clk, input logic signed [15:0] x0,y0,z0, output logic signed [15:0] x,y);
 logic signed [15:0] xs[0:8], ys[0:8], zs[0:8]; assign xs[0]=x0, ys[0]=y0, zs[0]=z0; localparam logic signed [15:0] AT[8]='{16'sd8192,16'sd4836,16'sd2555,16'sd1297,16'sd651,16'sd326,16'sd163,16'sd81};
 for(genvar i=0;i<8;i++) if(i%4==3) always_ff @(posedge clk) begin xs[i+1]<= zs[i]<0 ? xs[i]+(ys[i]>>>i) : xs[i]-(ys[i]>>>i); ys[i+1]<= zs[i]<0 ? ys[i]-(xs[i]>>>i):ys[i]+(xs[i]>>>i); zs[i+1]<= zs[i]<0? zs[i]+AT[i]:zs[i]-AT[i]; end
 else always_comb begin xs[i+1]= zs[i]<0 ? xs[i]+(ys[i]>>>i) : xs[i]-(ys[i]>>>i); ys[i+1]= zs[i]<0 ? ys[i]-(xs[i]>>>i):ys[i]+(xs[i]>>>i); zs[i+1]= zs[i]<0? zs[i]+AT[i]:zs[i]-AT[i]; end
 assign x=xs[8]; assign y=ys[8]; endmodule
module tborrow(input logic clk, input logic [7:0] a,b, output logic [7:0] q); // two phase latches
 logic [7:0] l1,l2,l3; always_latch if(clk) l1 = a+b; always_latch if(!clk) l2 = l1 ^ 8'h3c; always_latch if(clk) l3 = l2 + l1; assign q=l3; endmodule
module dualp(input logic ca, cb, input logic [3:0] aa, ab, input logic wa, wb, input logic [7:0] da, db, output logic [7:0] qa, qb); // true dual port, two clocks
 logic [7:0] m[16]; always_ff @(posedge ca) begin if(wa) m[aa]<=da; qa<=m[aa]; end always_ff @(posedge cb) begin if(wb) m[ab]<=db; qb<=m[ab]; end endmodule
module wfirst(input logic clk, input logic [3:0] a, input logic we, input logic [1:0] be, input logic [15:0] d, output logic [15:0] q); // write-first with = 
 logic [15:0] m[16]; always @(posedge clk) begin if(we) begin if(be[0]) m[a][7:0]=d[7:0]; if(be[1]) m[a][15:8]=d[15:8]; end q <= m[a]; end endmodule
module lz(input logic [63:0] a, output logic [6:0] n); // lzc tree in generate
 logic [63:0] v[0:6]; logic [6:0] c[0:6][0:63]; assign v[0]=a; for(genvar i=0;i<64;i++) assign c[0][i]='0;
 for(genvar l=0;l<6;l++) for(genvar i=0;i<(32>>l);i++) begin assign v[l+1][i]=v[l][2*i]|v[l][2*i+1]; assign c[l+1][i]= v[l][2*i+1] ? c[l][2*i+1] : c[l][2*i] + 7'(1<<l); end
 assign n = v[6][0] ? c[6][0] : 7'd64; endmodule
module bar(input logic clk, input logic [511:0] d, input logic [5:0] s, input logic l, output logic [511:0] q); logic [511:0] t; always_comb begin t=d; for(int i=0;i<6;i++) if(s[i]) t = l ? (t<<(8<<i))|(t>>(512-(8<<i))) : (t>>(8<<i)); end always_ff @(posedge clk) q<=t; endmodule
module fsm(input logic clk, rst_n, st, input logic [7:0] len, output logic busy, done, output logic [7:0] ad); typedef enum logic [2:0] {I=3'b001,R=3'b010,D=3'b100} s_t; s_t s,n; logic [7:0] c;
 always_comb begin n=s; done=0; unique case(1'b1) s[0]: if(st) n=R; s[1]: if(c==len) n=D; s[2]: begin n=I; done=1; end default:; endcase end
 always_ff @(posedge clk, negedge rst_n) if(!rst_n) begin s<=I; c<=0; end else begin s<=n; c<= s==R ? c+1 : '0; end assign busy= s inside {R,D}; assign ad=c; endmodule
module div(input logic clk, input logic s, input logic [15:0] n, input logic [7:0] d, output logic [15:0] q, output logic [7:0] r, output logic b); logic [4:0] c; logic [23:0] a; initial c=0;
 always_ff @(posedge clk) if(s) begin a<={8'b0,n}; c<=16; end else if(c!=0) begin automatic logic [24:0] t = {a,1'b0}; if(t[24:16]>=9'(d)) begin t[24:16] -= 9'(d); t[0]=1; end a<=t[23:0]; c<=c-1; end assign q=a[15:0]; assign r=a[23:16]; assign b=|c; endmodule
module satpk(input logic signed [3:0][15:0] a, input logic [1:0] m, output logic signed [3:0][7:0] y); function automatic logic signed [7:0] st(logic signed [15:0] v, int s); logic signed [16:0] t; t = 17'(v) + (s>0 ? 17'sd1 <<< (s-1) : 17'sd0); t >>>= s; return t>17'sd127 ? 8'sh7f : t<-17'sd128 ? 8'sh80 : t[7:0]; endfunction
 always_comb foreach(y[i]) y[i]=st(a[i], int'(m)*2); endmodule
