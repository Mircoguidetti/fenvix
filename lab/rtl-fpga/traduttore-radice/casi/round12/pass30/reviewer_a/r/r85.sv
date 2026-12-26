module r85s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r85(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd22; localparam logic [4:0] L = 5'd25;
  wire [4:0] t0 = 5'd8; wire [4:0] t1; wire [3:0] k0 = 4'd3, k1;
  r85s u(5'd4, 4'd5, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {2{(a || L[k1])}};
  always_ff @(posedge clk) begin y0 <= (((S.f[a[3:0]] || P[a[3:0]]) || $signed(b[1])) << k1[1:0]); y1 <= fu((t0[k0 +: 2] | P[3 +: 3]), (t0[5 +: 3] - P[-1+6:-1])); y2 <= fu((L[k1] << k1[1:0]), (t0[4+2:4] != a[2])); end
endmodule
