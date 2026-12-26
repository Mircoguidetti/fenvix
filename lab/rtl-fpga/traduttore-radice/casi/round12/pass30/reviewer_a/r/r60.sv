module r60s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r60(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd200; localparam logic [7:0] L = 8'd3;
  wire [7:0] t0 = 8'd18; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r60s u(8'd113, 4'd8, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[k1] >= t1[a[3:0]]) + (a[2] == P[k0 +: 1]));
  always_ff @(posedge clk) begin y0 <= fu((S.f[k1] & t0[k1]), (!L[k1])); y1 <= fu((b >= a), (P[k1] & t1)); if (((L[k0 +: 1] == t0[k1]) - (~&t1))) y2 <= (t1 << 2); else y2 <= b; end
endmodule
