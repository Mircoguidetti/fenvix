module r34s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r34(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7021; localparam logic [12:0] L = 13'd3409;
  wire [12:0] t0 = 13'd3085; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r34s u(13'd443, 4'd1, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ({t0[a[3:0]], t1[k0 +: 7]} >> 2);
  always_ff @(posedge clk) begin y0 <= fu((t1[k1] & t0[0]), (&S.f[a[3:0]])); y1[0] <= ((P[k0 +: 3] >= S.f[k1]) + (b[1] ? t0[a[3:0]] : P[11+0:11])); if (((S.f[12+2:12] ? P[12+1:12] : t0) + (t0 && t1[k0 +: 3]))) y2 <= (k1 != t1[k1]); else y2 <= b; end
endmodule
