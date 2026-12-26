module r47s(input [7:0] i, input [3:0] q, output [7:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r47(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [7:0] P = 8'd144; localparam logic [7:0] L = 8'd164;
  wire [7:0] t0 = 8'd53; wire [7:0] t1; wire [3:0] k0 = 4'd6, k1;
  r47s u(8'd128, 4'd1, t1, k1);
  struct packed {logic e; logic [7:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((t1[9+1:9] - t0[k1]) || (t1 << b[1:0]));
  always_ff @(posedge clk) begin y0 <= (((P[k0 +: 1] >> b[1:0]) && $signed(t0[6 +: 2])) && ((a[k1] * P[8+1:8]) & (!b))); y1 <= ((!S.f[a[3:0]]) && {2{a}}); y2[1] <= (!(!t0[k1])); end
endmodule
