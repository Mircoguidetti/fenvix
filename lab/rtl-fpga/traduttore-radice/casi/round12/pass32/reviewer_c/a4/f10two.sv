module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); logic [3:0] k = e; logic [3:0] r = k ^ 1; always_ff @(posedge clk) begin k <= 0; r <= r + 1; end assign q = r; endmodule
module t(input clk, input [3:0] a, output [3:0] o); s u(.clk, .e(a), .q(o)); endmodule
