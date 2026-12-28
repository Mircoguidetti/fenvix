module s(input [7:0] w, input [7:0] a, output logic [7:0] o); always @(w) o = a; endmodule
module t(input clk, input [7:0] a, output logic [7:0] o); s u(.w(8'd4), .a, .o); endmodule
