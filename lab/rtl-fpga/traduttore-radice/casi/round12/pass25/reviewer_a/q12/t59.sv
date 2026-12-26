
module t59(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) begin if ($rose(c)) q <= q + 1; end logic c1; always_ff @(posedge clk) begin c1 <= c; if (c && !c1) w <= w + 1; end assign y = q; assign e = w;
endmodule
