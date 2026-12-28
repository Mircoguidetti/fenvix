module s(input clk, input en, output logic [7:0] o); always @(en) o = en ? 8'd4 : 8'd5; endmodule
module t(input clk, input [7:0] a, output logic [7:0] o, p); s u(.clk, .en(1'b1), .o(o)); s v(.clk, .en(1'b0), .o(p)); endmodule
