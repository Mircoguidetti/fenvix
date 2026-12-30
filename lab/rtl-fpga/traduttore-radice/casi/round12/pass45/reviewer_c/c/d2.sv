// top d2_ddr
// top d2_casc
// top d2_pump
// top d2_div
// top d2_lat
// top d2_afifo
module d2_ddr(input logic clk,rst_n, input logic [3:0] d, output logic [7:0] w, output logic [3:0] dq); logic [3:0] h,l; always_ff @(posedge clk) h<=d; always_ff @(negedge clk) l<=d; always_ff @(posedge clk or negedge rst_n) if (!rst_n) w<=0; else w<={l,h}; assign dq=clk?w[3:0]:w[7:4]; endmodule
module d2_casc(input logic clk,rst_n, input logic signed [7:0] x, input logic signed [3:0][7:0] c, output logic signed [21:0] y);
 logic signed [7:0] d [4]; logic signed [21:0] p [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin d<='{default:'0}; p<='{default:'0}; end else begin d[0]<=x; p[0]<=x*$signed(c[0]); for (int i=1;i<4;i++) begin d[i]<=d[i-1]; p[i]<=p[i-1]+d[i-1]*$signed(c[i]); end end assign y=p[3]; endmodule
module d2_pump(input logic clk2x,rst_n, input logic [7:0] a0,b0,a1,b1, output logic [15:0] p0,p1); logic ph; logic clk1x; always_ff @(posedge clk2x or negedge rst_n) if (!rst_n) {clk1x,ph}<='0; else begin clk1x<=~clk1x; ph<=~ph; end
 logic [7:0] ra,rb; logic [15:0] m,m0; always_ff @(posedge clk2x) begin {ra,rb}<=ph?{a1,b1}:{a0,b0}; m<=ra*rb; m0<=m; end always_ff @(posedge clk1x) begin p0<=m0; p1<=m; end endmodule
module d2_div #(parameter N=5)(input logic clk,rst_n,byp, output logic co, output logic [3:0] q); logic [2:0] c; logic a,b; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c<=0; a<=0; end else begin c<= c==N-1?0:c+1; a<= c<N/2; end always_ff @(negedge clk or negedge rst_n) if (!rst_n) b<=0; else b<=a; assign co=byp?clk:a|b; always_ff @(posedge co or negedge rst_n) if (!rst_n) q<=0; else q<=q+1; endmodule
module d2_lat(input logic clk, input logic we, input logic [1:0] wa,ra, input logic [15:0] d, output logic [15:0] q); logic [15:0] dl; logic [3:0] wl,g; logic [15:0] m [4]; always_ff @(posedge clk) dl<=d; always_latch if (!clk) wl<=we?4'(1<<wa):'0; assign g=wl&{4{clk}}; for (genvar i=0;i<4;i++) always_latch if (g[i]) m[i]=dl; assign q=m[ra]; endmodule
module d2_afifo #(parameter A=3,W=8)(input logic wc,rc,wr_n,rd_n, input logic w,r, input logic [W-1:0] d, output logic [W-1:0] q, output logic full,empty); logic [A:0] wb,rb,wg,rg; logic [1:0][A:0] ws,rs; logic [W-1:0] m [1<<A]; function automatic logic [A:0] g(input logic [A:0] b); return b^(b>>1); endfunction
 wire wi=w&~full, ri=r&~empty; always_ff @(posedge wc or negedge wr_n) if (!wr_n) {wb,wg,rs}<='0; else begin wb<=wb+(A+1)'(wi); wg<=g(wb+(A+1)'(wi)); rs<={rs[0],rg}; end always_ff @(posedge wc) if (wi) m[wb[A-1:0]]<=d;
 always_ff @(posedge rc or negedge rd_n) if (!rd_n) {rb,rg,ws}<='0; else begin rb<=rb+(A+1)'(ri); rg<=g(rb+(A+1)'(ri)); ws<={ws[0],wg}; end always_ff @(posedge rc) if (ri) q<=m[rb[A-1:0]]; assign full=wg=={~rs[1][A:A-1],rs[1][A-2:0]}, empty=rg==ws[1]; endmodule
