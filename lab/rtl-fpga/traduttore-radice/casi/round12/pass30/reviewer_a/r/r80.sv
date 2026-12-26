module r80s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r80(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd228; localparam logic [7:0] L = 8'd88;
  wire [7:0] t0 = 8'd201; wire [7:0] t1; wire [3:0] k0 = 4'd7, k1;
  r80s u(8'd227, 4'd7, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((P[8 +: 2] ? t0[k1] : b[1]) < (t1[9 +: 2] - b[1]));
  always_ff @(posedge clk) begin y0 <= ({a[8 +: 7], P} || (a < P[k1])); y1 <= ((1'b1 != a) | (a[k0 +: 3] != P[a[3:0]])); if (((b[1] | P[k1]) & (L[8+1:8] ? b : P[k0 +: 3]))) y2 <= (t1[k0 +: 1] ? t1[k0 +: 7] : t1); else y2 <= b; end
endmodule
