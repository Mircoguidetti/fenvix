
module t16(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin q <= a; if (c) q[3:0] <= i; if (n[0]) q[n[2:1] * 4 +: 4] <= m; end always_ff @(posedge clk) begin w = a; if (c) w[3:0] = i; if (n[0]) w[n[2:1] * 4 +: 4] = m; end assign y = q; assign e = w;
endmodule
