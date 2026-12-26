//# a1
module c #(parameter P = 0)(output logic [7:0] o); generate case (P) 4'hf: assign o = 1; 32'hffffffff: assign o = 2; -2: assign o = 3; default: assign o = 9; 3, 4: assign o = 4; endcase endgenerate endmodule
module t(input clk, input [7:0] a, output [31:0] o, output [7:0] p); c #(-1) u(o[7:0]); c #(15) v(o[15:8]); c #(-2) w(o[23:16]); c #(4) x(o[31:24]); assign p = a; endmodule
