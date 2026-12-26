
module t73(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic [15:0] acc; always @(posedge clk) begin : bb integer k; reg [15:0] t; t = acc; for (k = 0; k < 4; k = k + 1) begin if (a[k]) t = t + (s <<< k); else t = t ^ k; end acc <= t; q <= t; end assign y = q; assign e = acc;
endmodule
