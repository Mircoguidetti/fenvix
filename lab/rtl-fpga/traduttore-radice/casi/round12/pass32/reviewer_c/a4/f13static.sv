module s(input clk, input logic [3:0] e = 4'd9, input [3:0] a, output logic [3:0] q); function automatic logic [3:0] f(input logic [3:0] x); return x + e; endfunction always_ff @(posedge clk) begin static logic [3:0] c = e; c = c + a; q <= c; end endmodule
module t(input clk, input [3:0] a, output [3:0] o); s u(.clk, .e(a), .a, .q(o)); endmodule
