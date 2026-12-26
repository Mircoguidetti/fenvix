
module t47(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [1:0] dv; always_ff @(posedge clk) dv <= dv + 1; always_ff @(posedge dv[1]) q <= q + 1; always_ff @(posedge clk) if (dv == 1) w <= w + 1; assign y = q; assign e = w;
endmodule
