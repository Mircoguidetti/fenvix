module fadd (input logic clk, input logic [31:0] a, b, output logic [31:0] y); logic [31:0] x, z; logic [7:0] d; logic [27:0] mx, mz, s; logic [4:0] l; logic [8:0] e; logic [23:0] m;
  always_comb begin if (a[30:0] >= b[30:0]) {x, z} = {a, b}; else {x, z} = {b, a}; d = x[30:23] - z[30:23]; mx = {2'b01, x[22:0], 3'b0}; mz = {2'b01, z[22:0], 3'b0}; mz = d > 27 ? 28'd1 : (mz >> d) | 28'(|(mz & ((28'd1 << d) - 1))); s = x[31] ^ z[31] ? mx - mz : mx + mz;
    l = 0; for (int i = 27; i >= 0; i--) if (s[i]) begin l = 27 - i; break; end s = s << l; e = x[30:23] + 1 - l; m = s[27:4] + (s[3] & (|s[2:0] | s[4])); y = {x[31], e[7:0], m[22:0]}; end endmodule
module t03 #(parameter L = 128) (input logic clk, input logic [L-1:0][31:0] d, output logic [31:0] q); // tree of 127 fp adders, registers at each level
  logic [2*L-1:1][31:0] n; for (genvar i = 0; i < L; i++) assign n[L+i] = d[i]; for (genvar i = 1; i < L; i++) begin : g logic [31:0] y; fadd u (.clk, .a(n[2*i]), .b(n[2*i+1]), .y); always_ff @(posedge clk) n[i] <= y; end assign q = n[1];
endmodule
