module q7(input clk, c, input [7:0] a, b, output [7:0] o); wire r = 1; wire s = r; logic [7:0] q, p; always @(posedge s) q = 3; always @(q) p = q + a; assign o = p; endmodule
