// st5 gen case typed string param with trailing
module c #(parameter string M = "FAST")(input [7:0] a, output [31:0] g); if (M == "FAST") assign g = a + 1; else if (M == {"SL", "OW"}) assign g = a + 2; else assign g = a + 3; endmodule
module t(input [7:0] a, output [31:0] g, h, g1, h1); c #("SLOW") u(a, g); assign h = a + 2; c #(.M("")) v(a, g1); assign h1 = a + 3; endmodule
