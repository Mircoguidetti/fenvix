
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x; wire [3:0] h, l; alias x = {h, l}; assign h = a; assign l = b; assign o = x; assign e = {a[3:0], b[3:0]};
endmodule
