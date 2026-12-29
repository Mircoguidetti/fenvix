module s(input clk, input [3:0] e = 4'd9, output logic [3:0] q); always_ff @(posedge clk) q <= e; endmodule
module m(input clk, input [3:0] e = 4'd7, output [3:0] q); s x(.clk, .e, .q); endmodule
module t(input clk, input [3:0] d, output [3:0] o, o2, o3); logic [3:0] k = 4'd0; m u(.clk, .e(k), .q(o)); m u2(.clk, .q(o2)); m u3(.clk, .e(d), .q(o3)); endmodule
