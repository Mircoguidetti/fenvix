// carry save multiplier tree + booth, pipelined, with isolation of the operands and a residue check mod 3
module csa #(parameter int W=36) (input logic [W-1:0] a,b,c, output logic [W-1:0] s, k); assign s=a^b^c; assign k={(a[W-2:0]&b[W-2:0])|(b[W-2:0]&c[W-2:0])|(a[W-2:0]&c[W-2:0]),1'b0}; endmodule
module e03 #(parameter int N=16, parameter int W=2*N+4) (input logic clk, rst_n, en, sgn, input logic [N-1:0] a, b, input logic [2*N-1:0] c, output logic [2*N-1:0] p, output logic pv, err);
  localparam int P = N/2+1; logic [N+1:0] ax, bx; logic [N+2:0] bb; logic [P:0][W-1:0] pp; logic [N-1:0] ai, bi; logic e1; logic sg; logic [2*N-1:0] c1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin e1<=0; ai<=0; bi<=0; sg<=0; c1<=0; end else begin e1<=en; if (en) begin ai<=a; bi<=b; sg<=sgn; c1<=c; end end
  assign ax={{2{sg&ai[N-1]}},ai}; assign bx={{2{sg&bi[N-1]}},bi}; assign bb={bx,1'b0};
  for (genvar i=0;i<P;i++) begin : g logic [2:0] t; logic signed [N+2:0] m; assign t=bb[2*i+:3];
    always_comb case (t) 3'b001,3'b010: m=$signed({ax[N+1],ax}); 3'b011: m=$signed({ax,1'b0}); 3'b100: m=-$signed({ax,1'b0}); 3'b101,3'b110: m=-$signed({ax[N+1],ax}); default: m='0; endcase
    assign pp[i] = W'(m) << (2*i); end
  assign pp[P] = W'(c1);
  // reduction 10 -> 2
  localparam int LV=5; logic [W-1:0] t [0:LV][0:P]; function automatic int cnt(int l); int n=P+1; for (int i=0;i<l;i++) n = (n/3)*2 + n%3; return n; endfunction
  for (genvar i=0;i<=P;i++) assign t[0][i]=pp[i];
  for (genvar l=0;l<LV;l++) begin : lv localparam int C=cnt(l); for (genvar k=0;k<C/3;k++) begin : cc csa #(W) u(.a(t[l][3*k]),.b(t[l][3*k+1]),.c(t[l][3*k+2]),.s(t[l+1][2*k]),.k(t[l+1][2*k+1])); end for (genvar k=0;k<C%3;k++) assign t[l+1][2*(C/3)+k]=t[l][3*(C/3)+k]; end
  function automatic logic [1:0] mod3(input logic [2*N-1:0] x); logic [3:0] r; r=0; for (int i=0;i<N;i++) begin r = 4'(r[1:0]) + 4'(x[2*i+:2]); if (r>=3) r-=3; end return r[1:0]; endfunction
  logic [W-1:0] s2,k2; logic e2, chk; logic [1:0] m2; logic [3:0] mm;
  always_ff @(posedge clk) if (e1) begin s2<=t[LV][0]; k2<=t[LV][1]; mm <= 4'(mod3(32'(ai)))*4'(mod3(32'(bi))) + 4'(mod3(c1)); chk<=~sg; end
  wire [W-1:0] f = s2+k2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin e2<=0; pv<=0; p<=0; err<=0; end else begin e2<=e1; pv<=e2; if (e2) begin p<=f[2*N-1:0]; err <= chk && mod3(f[2*N-1:0]) != mm % 3; end end
endmodule
