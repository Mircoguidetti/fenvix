// d14 latch below
module s(input en, input [3:0] a, output reg [3:0] q); always @* if (en) q = a; endmodule
module t(input clk, input en, input [3:0] a, output [3:0] y); logic [3:0] w; initial w = 4'd2; s u(.en(en), .a(a), .q(w)); assign y = w; endmodule
