module s(input [7:0] w, output logic [7:0] o); always @(w) o = w + 8'd3; endmodule
module t(input clk, input [7:0] a, output logic [7:0] o, p); s u(.w(8'd4), .o(o)); s v(.w(a), .o(p)); endmodule
