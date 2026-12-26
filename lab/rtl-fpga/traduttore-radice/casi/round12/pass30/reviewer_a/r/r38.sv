module r38s(input [12:0] i, input [3:0] q, output [12:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r38(input clk, input [12:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [12:0] P = 13'd7545; localparam logic [12:0] L = 13'd5564;
  wire [12:0] t0 = 13'd6747; wire [12:0] t1; wire [3:0] k0 = 4'd12, k1;
  r38s u(13'd1889, 4'd2, t1, k1);
  struct packed {logic e; logic [12:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = {2{$signed(t1[11 +: 1])}};
  always_ff @(posedge clk) begin y0 <= fu((t0[11 +: 3] << b[1:0]), (3'd5 >= S.f[k1])); if (((S.f[13 +: 3] | a) >= (t0[0] - a[k0 +: 3]))) y1 <= {L[k1], P[k0 +: 2]}; else y1 <= b; y2 <= (!(t0 + 1'b1)); end
endmodule
