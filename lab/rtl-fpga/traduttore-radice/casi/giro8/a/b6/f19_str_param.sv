module c #(parameter MODE = "FAST", parameter [8*4-1:0] S = "ab")(input [7:0] a, output [7:0] y); generate if (MODE == "SLOW") assign y = a; else if (MODE == "FAST ") assign y = a + 1; else if (MODE == "FAST") assign y = a + 2; else assign y = a + S[7:0]; endgenerate endmodule
module f19_str_param(input clk, input [7:0] a, output reg [7:0] q); wire [7:0] x, y, z; c u(a, x); c #("SLOW") v(a, y); c #("NO", "z") w(a, z); always @(posedge clk) q <= x ^ (y << 1) ^ (z << 2);
endmodule
