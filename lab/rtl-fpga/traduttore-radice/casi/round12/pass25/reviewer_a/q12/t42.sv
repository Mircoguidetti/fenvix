
module t42(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) if (rst) q <= 0; else begin q <= q + 1; if (n == 1) q <= 3; else if (n == 2) q[3:0] <= 9; end always_ff @(posedge clk) if (rst) w <= 0; else w <= n == 1 ? 3 : n == 2 ? {12'((w + 1) >> 4), 4'd9} : w + 1; assign y = q; assign e = w;
endmodule
