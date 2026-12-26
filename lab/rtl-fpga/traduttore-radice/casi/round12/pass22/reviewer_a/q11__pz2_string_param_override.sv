// pz2 string param override
module sub #(parameter S = "ab")(input [7:0] a, output [15:0] o); generate if (S == "cd") assign o = a; else assign o = ~a; endgenerate endmodule
module t(input [7:0] a, output [15:0] g, h); sub #("cd") u(a, g); assign h = a; endmodule
