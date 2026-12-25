module s #(parameter P=3)(input [7:0] a, output [31:0] b); assign b = (P >> 1) + a; endmodule
module t(input clk, input [7:0] d, output [31:0] o, p); s u(d,o); defparam u.P = 4'hf + 4'h1; s #(8'hff + 8'h1) v(d,p); endmodule
