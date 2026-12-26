
module t61(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin if (c) q <= $past(a, 1, n[0]); end logic [15:0] c1; always_ff @(posedge clk) begin if (n[0]) c1 <= a; if (c) w <= c1; end assign y = q; assign e = w;
endmodule
