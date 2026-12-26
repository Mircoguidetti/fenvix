
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) unique if (a[1:0] == 0) y <= 1; else if (a[1:0] == 1) y <= 2; else if (a[1:0] == 2) y <= 3; else y <= 4; logic [7:0] z; always_ff @(posedge clk) z <= a[1:0] + 1; assign o = y; assign e = z;
endmodule
