// st4 gen case string
module c #(parameter M = "FAST")(input [7:0] a, output [31:0] g); case (M) "FAST": assign g = a + 1; "SLOW", "SLOWER": assign g = a + 2; default: assign g = a + 3; endcase endmodule
module t(input [7:0] a, output [31:0] g, h, g1, h1); c #("SLOWER") u(a, g); assign h = a + 2; c #("fast") v(a, g1); assign h1 = a + 3; endmodule
