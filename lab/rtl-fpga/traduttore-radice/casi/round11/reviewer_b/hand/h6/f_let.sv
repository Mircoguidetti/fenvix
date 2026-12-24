//C clk=2
module f_let(input clk, input [3:0] a, b, output reg [3:0] y, output reg z); let mx(p, q) = p > q ? p : q; always @(posedge clk) begin y <= mx(a, b); z <= a dist {1, 2}; end endmodule
