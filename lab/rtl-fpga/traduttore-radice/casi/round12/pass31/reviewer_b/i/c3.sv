module sub(input clk, input [3:0] a = 4'hf, input e = 1'b1, output logic [3:0] q); always_ff @(negedge clk) q <= q + a; endmodule
module c3(input clk, input [3:0] x, output [3:0] y); logic [3:0] g0 = 4'h9; logic f = 1'b1; always_ff @(posedge clk) begin g0 <= g0 + x; f<=~f; end sub u(.clk, .a(g0), .e(~f), .q(y)); endmodule
