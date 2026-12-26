
module t63(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin q <= {$past(m) < 0, $past(m) >>> 1 == -1, 4'($past(m + i))}; end logic signed [3:0] c1; logic [3:0] i1; always_ff @(posedge clk) begin c1 <= m; i1 <= i; w <= {c1[3], c1[3:1] == 7, 4'(c1 + i1)}; end assign y = q; assign e = w;
endmodule
