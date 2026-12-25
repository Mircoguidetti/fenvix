module qc(input clk, c, input [7:0] a, b, output [7:0] o); logic [1:0] e; always_comb begin e = 0; e[a[0]] = 1; end logic [7:0] n = 0; always @(posedge e[0]) n <= n + 1; assign o = n; endmodule
