
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [9:0] y; assign y = {<<4{a[7:0], b[1:0]}}; assign o = y; wire [9:0] v = {a, b[1:0]}; assign e = {v[3:0], v[7:4], v[9:8]};
endmodule
