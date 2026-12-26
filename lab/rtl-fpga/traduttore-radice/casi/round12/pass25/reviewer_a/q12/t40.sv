
module t40(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin automatic logic [15:0] t; if (c) t = a; else t = 5; q <= t; end always_ff @(posedge clk) w <= c ? a : 5; assign y = q; assign e = w;
endmodule
