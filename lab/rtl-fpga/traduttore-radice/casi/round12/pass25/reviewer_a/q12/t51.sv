
module t51(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; bit b2; always_ff @(posedge clk) begin b2 = !b2; if (b2) q <= q + 1; end bit b3; always_ff @(posedge clk) begin b3 <= !b3; if (!b3) w <= w + 1; end assign y = q; assign e = w;
endmodule
