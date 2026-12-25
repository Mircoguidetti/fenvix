// shared line numbers, generated names, escaped names that look like others
module o1(input clk, input [1:0] i, input [7:0] a, b, output [7:0] y, z, w);
 logic [7:0] \m[0] ; logic [7:0] m [2]; logic [7:0] \u.r ;
 always_ff @(posedge clk) begin \m[0] <= a; m[i[0]] <= b; \u.r <= a ^ b; end
 sub u(clk, a, w); assign y = \m[0] ^ m[0]; assign z = \u.r + m[1];
endmodule
module sub(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] r; always_ff @(posedge clk) begin r <= a + 1; q <= r; end endmodule
