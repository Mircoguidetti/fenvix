module r8s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r8(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd27; localparam logic [4:0] L = 5'd8;
  wire [4:0] t0 = 5'd21; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r8s u(5'd26, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = (!(t0[0] && S.f[k1]));
  always_ff @(posedge clk) begin y0 <= (!(~|(!t1))); y1 <= fu((L[k1] | P[k1]), (t0[0] << b[1:0])); if (((t1 + k0) & (L[k1] ^ P[k0 +: 3]))) y2 <= (S.f[5 +: 2] - t1[k0 +: 1]); else y2 <= b; end
endmodule
