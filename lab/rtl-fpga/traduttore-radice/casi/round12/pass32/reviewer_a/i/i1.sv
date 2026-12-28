// i1 only the copy that moves
module s(input clk, input a, input [3:0] c, output reg [3:0] y); reg [3:0] r; reg e; always @(posedge clk) begin r <= c; e <= a; end wire k = a & ~a | e; always @(k) y = r; endmodule
module t(input clk, input a, b, input [3:0] c, output [3:0] z); logic [3:0] q; initial q = 4'd2; s v(clk, a ^ b, c, q); assign z = q; endmodule
