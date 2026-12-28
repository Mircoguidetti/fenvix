module s(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= $past(a); endmodule
module t(input clk, input [3:0] a, output logic [3:0] o); logic [3:0] r = 4'd5; always_ff @(posedge clk) r <= a; s u(.clk, .a(r), .o); endmodule
