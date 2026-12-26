//# a2
module c #(parameter M = "FAST", parameter N = "A")(output logic [15:0] o); generate if (M == "FAST") assign o[7:0] = 1; else if (M == "SLOW") assign o[7:0] = 2; else assign o[7:0] = 3; case (N) "A": assign o[15:8] = 1; "AB": assign o[15:8] = 2; default: assign o[15:8] = 3; endcase endgenerate endmodule
module t(input clk, input [7:0] a, output [63:0] o, output [7:0] p); c #("FAST", "AB") u(o[15:0]); c #("SLOW") v(o[31:16]); c #("SLOWER", "B") w(o[47:32]); c #("", "") x(o[63:48]); assign p = a; endmodule
