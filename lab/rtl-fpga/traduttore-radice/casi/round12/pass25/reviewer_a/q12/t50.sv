
module t50(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk or negedge c) if (!c) q <= 0; else q <= q + 1; assign y = q; assign e = q;
endmodule
