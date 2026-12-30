// top a1_red
// top a1_mac
// top a1_sys
// recursive reduction tree, any N, signed growth
module a1_tree #(parameter int N=5, W=8, OW=W+$clog2(N)) (input logic signed [W-1:0] x [N], output logic signed [OW-1:0] y);
 if (N==1) begin : leaf assign y = OW'(x[0]); end
 else begin : nd
  localparam int L=N/2, R=N-L;
  logic signed [W+$clog2(L)-1:0] a; logic signed [W+$clog2(R)-1:0] b; logic signed [W-1:0] xl [L], xr [R];
  always_comb begin foreach (xl[i]) xl[i]=x[i]; foreach (xr[i]) xr[i]=x[L+i]; end
  a1_tree #(.N(L),.W(W)) l(.x(xl),.y(a)); a1_tree #(.N(R),.W(W)) r(.x(xr),.y(b));
  assign y = a + b;
 end
endmodule
module a1_red(input logic clk, input logic signed [7:0] x [7], y [7], input logic en, output logic signed [18:0] s, output logic signed [31:0] acc);
 logic signed [15:0] p [7];
 for (genvar i=0;i<7;i++) always_ff @(posedge clk) if (en) p[i] <= x[i]*y[i];
 a1_tree #(.N(7),.W(16)) t(.x(p),.y(s));
 always_ff @(posedge clk) acc <= en ? acc + s : acc >>> 1;
endmodule
package a1_pk;
 typedef enum logic [1:0] {I4,I8,BF,NOP} fmt_e;
 typedef struct packed {fmt_e f; logic sgn; logic [3:0] sh; logic rnd;} cfg_t;
 function automatic logic signed [31:0] rshr(input logic signed [31:0] v, input cfg_t c);
  logic signed [32:0] t; t = 33'(v);
  if (c.rnd && c.sh != 0) t += 33'sd1 <<< (c.sh-1);
  return 32'(t >>> c.sh);
 endfunction
 function automatic logic signed [7:0] sat8(input logic signed [31:0] v);
  if (v > 127) return 8'sd127; else if (v < -128) return -8'sd128; return v[7:0];
 endfunction
endpackage
module a1_mac import a1_pk::*; (input logic clk, rst_n, input cfg_t cfg, input logic [7:0] a,b, input logic clr, output logic signed [7:0] q, output logic signed [31:0] acc);
 logic signed [31:0] p;
 always_comb begin
  p = '0;
  unique case (cfg.f)
   I4: for (int i=0;i<2;i++) p += cfg.sgn ? 32'(signed'(a[4*i+:4])*signed'(b[4*i+:4])) : 32'(a[4*i+:4]*b[4*i+:4]);
   I8: p = cfg.sgn ? 32'($signed(a)*$signed(b)) : 32'(a*b);
   BF: p = signed'({1'b0,a}) * signed'(b);
   NOP: ;
  endcase
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {acc,q} <= '0; else begin acc <= clr ? p : acc+p; q <= sat8(rshr(acc,cfg)); end
endmodule
module a1_pe #(parameter type T=logic signed [7:0], parameter type A=logic signed [23:0])(input logic clk,rst_n,ld,sw,v, input T ai, input A pi, output T ao, output A po, output logic vo);
 T w [2]; logic s;
 always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin w <= '{default:'0}; s<=0; ao<='0; po<='0; vo<=0; end
  else begin vo<=v; if (ld) w[~s] <= T'(pi); if (sw) s<=~s; if (v) begin ao<=ai; po<=pi + ai*w[s]; end else if (ld) po<=pi; end
endmodule
module a1_sys #(parameter R=3,C=3)(input logic clk,rst_n,ld,sw,v, input logic [R-1:0][7:0] a, input logic [C-1:0][23:0] p, output logic signed [23:0] q [C], output logic [C-1:0] qv);
 logic signed [7:0] h [R][C+1]; logic signed [23:0] d [R+1][C]; logic [C:0] vh [R];
 for (genvar r=0;r<R;r++) begin : row
  assign h[r][0]=a[r]; assign vh[r][0]=v;
  for (genvar c=0;c<C;c++) begin : col a1_pe u(.clk,.rst_n,.ld,.sw,.v(vh[r][c]),.ai(h[r][c]),.pi(d[r][c]),.ao(h[r][c+1]),.po(d[r+1][c]),.vo(vh[r][c+1])); end
 end
 for (genvar c=0;c<C;c++) begin assign d[0][c]=p[c], q[c]=d[R][c]; assign qv[c]=vh[R-1][c+1]; end
endmodule
