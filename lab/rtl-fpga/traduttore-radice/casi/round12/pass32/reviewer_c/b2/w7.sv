module s(input [7:0] w, input [7:0] a, output logic [7:0] o); always @(w) o = o + a; endmodule
module t(input clk, input [7:0] a, output logic [7:0] o, p); s u(.w(8'd4), .a, .o); s v(.w(a), .a, .o(p)); endmodule
