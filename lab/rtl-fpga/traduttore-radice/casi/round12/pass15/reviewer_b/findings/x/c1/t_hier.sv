module t_hier(input clk, input [7:0] a, output [7:0] y); if (1) begin : g logic [7:0] k; end always_comb g.k = a; assign y = g.k; endmodule
