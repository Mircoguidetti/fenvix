module n2(input logic clk, input logic [3:0] u, input logic [15:0] v, input logic signed [3:0] s, output logic a, b, c, output logic [3:0] e, output logic f);
  assign a = $signed(u) < 4 ? v[u + 4'd8 - 4'd8] : 1'b0;
  logic [9:0] w; assign w = v[9:0]; assign b = $signed(u) < 10 ? w[u] : 1'b0;
  logic [9:2] x; assign x = v[9:2]; assign c = (s > 1) ? x[s] : 1'b0;
  logic [11:4] y; assign y = v[7:0]; assign e = (u > 3 && u < 9) ? y[u +: 4] : 4'h0; assign f = (s < 4) ? y[s+4] : 1'b0;
endmodule
