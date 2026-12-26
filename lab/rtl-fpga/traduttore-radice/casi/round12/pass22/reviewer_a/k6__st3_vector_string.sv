// st3 vector string
module c #(parameter M = "FAST")(input [7:0] a, output [31:0] g); function automatic int f(input [8*8-1:0] s); case (s) "FAST": return 1; "SLOW": return 2; "SLOWER": return 4; default: return 3; endcase endfunction localparam P = f(M); assign g = P + a; endmodule
module t(input [7:0] a, output [31:0] g, h, g1, h1); c #("SLOWER") u(a, g); assign h = a + 4; c v(a, g1); assign h1 = a + 1; endmodule
