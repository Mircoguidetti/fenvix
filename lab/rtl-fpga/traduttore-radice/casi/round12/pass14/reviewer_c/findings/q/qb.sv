module qb(input clk, c, input [7:0] a, b, output [7:0] o); logic e; always @(posedge clk) begin e = 0; if (c) e = 1; end logic [7:0] n = 0; always @(posedge e) n <= n + 1; assign o = n; endmodule
