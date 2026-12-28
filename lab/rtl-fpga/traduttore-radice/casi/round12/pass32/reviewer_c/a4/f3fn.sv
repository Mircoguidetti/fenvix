module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); function logic [3:0] f(input int k); return e + k; endfunction logic [3:0] r = f(1); always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module t(input clk, input [3:0] a, output [3:0] o); s u(.clk, .e(a), .q(o)); endmodule
