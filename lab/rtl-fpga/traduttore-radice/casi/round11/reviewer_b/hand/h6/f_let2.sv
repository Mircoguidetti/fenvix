//C clk=2
module f_let2(input clk, input [3:0] a, b, output reg [3:0] y); let mx(p, q) = p > q ? p : q; always @(posedge clk) y <= mx(a, b); endmodule
