module i04 (input logic clk, input logic [31:0] x, input logic signed [7:0] a, b, input logic [2:0] i, output logic [15:0] o1, output logic signed [15:0] o2, o3, output logic [31:0] o4, output logic [8:0] o5, output logic [3:0] o6, output logic signed [15:0] o7, output logic [15:0] o8, output logic [7:0] o9, output logic oa);
  logic signed [7:0] m [0:7]; logic signed [3:0][7:0] v; assign v = x; integer k; always_ff @(posedge clk) begin m[i] <= a; o1 <= m[i] + m[i + 1]; end
  assign o2 = m[i] * b; assign o3 = (a + b) >>> 1; assign o4 = {4{a}} ^ {16{a[1:0]}}; assign o5 = a[6:0] + b[6:0] + 1'b1; assign o6 = $countones(a) - 1; assign o7 = i[0] ? a : x[7:0]; assign o8 = i[1] ? a : b; assign o9 = x[i*4 +: 8] - x[i*4+7 -: 4]; assign oa = a == b[7:0] || &a[3:0] && ~|b;
endmodule
