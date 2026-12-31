//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [3:0] h, l; always_ff @(posedge clk) {h, l} <= a + b; assign y = {l, h}; assign z = 0;
endmodule
