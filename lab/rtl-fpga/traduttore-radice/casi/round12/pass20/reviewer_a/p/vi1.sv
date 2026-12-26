
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x = 8'h5a; always_ff @(posedge clk) if (c) x <= a; logic [7:0] y; initial y = 8'h5a; always_ff @(posedge clk) y <= c ? a : y; assign o = x; assign e = y;
endmodule
