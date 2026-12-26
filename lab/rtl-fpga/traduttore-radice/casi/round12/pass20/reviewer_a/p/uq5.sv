
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [1:0] y; always_ff @(posedge clk) unique if (a[3:0] < 8) y <= 1; else if (a[3:0] > 5) y <= 2; logic [1:0] z; always_ff @(posedge clk) z <= a[3:0] < 8 ? 1 : 2; assign o = y; assign e = z;
endmodule
