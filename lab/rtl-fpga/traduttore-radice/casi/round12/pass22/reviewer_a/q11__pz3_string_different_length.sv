// pz3 string different length
module sub #(parameter S = "ab")(input [7:0] a, output [15:0] o); assign o = $bits(S) + (S == "abc"); endmodule
module t(input [7:0] a, output [15:0] g, h); sub #("abc") u(a, g); assign h = 25; endmodule
