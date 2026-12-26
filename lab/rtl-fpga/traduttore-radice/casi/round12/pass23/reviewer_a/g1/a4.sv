//# a4
module c #(parameter W = 4, parameter D = 1 << W, localparam L = D - 1, parameter Z = W + 1)(output logic [31:0] o); assign o = {W[7:0], D[7:0], L[7:0], Z[7:0]}; endmodule
module t(input clk, input [7:0] a, output [95:0] o, output [7:0] p); c #(.W(5)) u(o[31:0]); c #(3, 9) v(o[63:32]); c #(.D(7)) w(o[95:64]); assign p = a; endmodule
