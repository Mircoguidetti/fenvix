module t(input clk, input [64:0] x, z, input s, output logic [64:0] o0, o1, o2, o3);
  logic [64:0] b[1:0]; logic [64:0] c[0:1]; wire [64:0] w[0:1]; assign w = b; assign b[1] = x; assign b[0] = z; always_comb c = b;
  logic [99:0] e[1:0][1:0], f[1:0][0:1]; always_comb begin e[0][0] = x; e[0][1] = z; e[1][0] = {x, 3'd1}; e[1][1] = {z, 3'd2}; f = e; end
  assign o0 = w[0]; assign o1 = c[1]; assign o2 = f[1][0][64:0]; assign o3 = f[0][s][64:0];
endmodule
