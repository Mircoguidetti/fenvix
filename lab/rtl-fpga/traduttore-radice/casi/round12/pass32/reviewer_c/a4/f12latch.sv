module s(input clk, input en, input logic [3:0] e = 4'd9, output logic [3:0] q); always_latch if (en) q = e; endmodule
module t(input clk, input [3:0] a, output [3:0] o); logic en = 1; always_ff @(posedge clk) en <= 0; logic [3:0] g; always_ff @(posedge clk) g <= a; s u(.clk, .en, .e(g), .q(o)); endmodule
