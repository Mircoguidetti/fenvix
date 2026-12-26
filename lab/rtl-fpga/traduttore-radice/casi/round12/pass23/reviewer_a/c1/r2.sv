//# r2
module c #(parameter int P = 1)(input [7:0] d, output [31:0] o); assign o = P + d; endmodule
module t(input clk, input [7:0] d, output logic [31:0] o); c #(.P(2.5)) u(d,o); endmodule
