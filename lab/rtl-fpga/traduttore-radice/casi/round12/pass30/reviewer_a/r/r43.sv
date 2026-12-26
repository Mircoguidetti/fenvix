module r43s(input [4:0] i, input [3:0] q, output [4:0] o, output [3:0] z); assign o = i; assign z = q; endmodule
module r43(input clk, input [4:0] a, input [7:0] b, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output [7:0] w);
  parameter [4:0] P = 5'd25; localparam logic [4:0] L = 5'd23;
  wire [4:0] t0 = 5'd6; wire [4:0] t1; wire [3:0] k0 = 4'd4, k1;
  r43s u(5'd20, 4'd2, t1, k1);
  struct packed {logic e; logic [4:0] f;} S; assign S = {1'b1, a};
  function automatic logic [7:0] fu(input logic [7:0] p, input logic [7:0] q); return p ^ (q >> 1); endfunction
  assign w = ((L[5+0:5] && P[a[3:0]]) + (P[k1] | P[4+6:4]));
  always_ff @(posedge clk) begin if (((S.f[6+0:6] - P[a[3:0]]) == $signed(k0))) y0 <= {2{L[k1]}}; else y0 <= b; y1 <= fu($signed(t0[0]), (P[a[3:0]] - P[a[3:0]])); y2[1] <= ((P[5 +: 1] << 1) - $signed(1'b1)); end
endmodule
