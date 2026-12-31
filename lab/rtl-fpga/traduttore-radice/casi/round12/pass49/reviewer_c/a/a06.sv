//C a06 clk=2
// softmax: exp by table with interpolation, sum tree, reciprocal by newton, normalise
package sm_pkg;
  localparam int N = 8, IW = 8, FW = 16;
  typedef logic [FW-1:0] fx_t;
  function automatic fx_t expq(input int i); longint t; t = 65535; for (int k = 0; k < i; k++) t = (t * 61565) >> 16; return fx_t'(t); endfunction
  typedef fx_t tab_t [64];
  function automatic tab_t mk(); for (int i = 0; i < 64; i++) mk[i] = expq(i); endfunction
  localparam tab_t EXP = mk();
endpackage
module a06 import sm_pkg::*; (input logic clk, rst_n, iv, input logic signed [IW-1:0] x [N], output logic ov, output fx_t y [N]);
  logic signed [IW-1:0] mx [2*N-1]; logic [IW:0] df [N]; fx_t e [N], e2 [N], e3[N]; logic [FW+2:0] s, s_q; logic [31:0] rc; logic [3:0] v;
  always_comb begin
    for (int i = 0; i < N; i++) mx[N-1+i] = x[i];
    for (int i = N-2; i >= 0; i--) mx[i] = mx[2*i+1] > mx[2*i+2] ? mx[2*i+1] : mx[2*i+2];
  end
  always_ff @(posedge clk) begin
    for (int i = 0; i < N; i++) begin df[i] <= mx[0] - x[i]; e[i] <= df[i] > 63 ? '0 : EXP[df[i][5:0]]; e2[i] <= e[i]; e3[i] <= e2[i]; end
    s_q <= s; rc <= s_q == 0 ? '1 : 32'hffff_ffff / s_q;
    for (int i = 0; i < N; i++) y[i] <= fx_t'((48'(e3[i]) * rc) >> 16);
  end
  always_comb begin s = '0; foreach (e[i]) s += e[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {ov, v} <= '0; else {ov, v} <= {v, iv};
endmodule
