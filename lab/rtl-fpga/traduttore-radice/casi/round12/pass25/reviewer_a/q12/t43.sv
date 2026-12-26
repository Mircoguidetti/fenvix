
module t43(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) for (int j = 0; j < 16; j++) if (j == i) q[j] <= c; else if (j > i) q[j] <= a[j]; always_ff @(posedge clk) begin w[i] <= c; for (int j = 0; j < 16; j++) if (j > i) w[j] <= a[j]; end assign y = q; assign e = w;
endmodule
