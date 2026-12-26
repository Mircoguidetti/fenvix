
module t41(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [3:0] cnt; always_ff @(posedge clk) begin cnt <= cnt + 1; if (cnt == 9) begin cnt <= 0; q <= q + 1; end end logic [3:0] k; always_ff @(posedge clk) begin k <= k == 9 ? 0 : k + 1; w <= w + (k == 9); end assign y = q; assign e = w;
endmodule
