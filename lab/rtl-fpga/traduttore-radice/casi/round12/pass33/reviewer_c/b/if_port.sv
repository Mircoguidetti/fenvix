interface fi(input [3:0] w); logic [3:0] v = 4'd6; endinterface
module s(input clk, input [3:0] d, fi f, output logic [3:0] q); always_ff @(posedge clk) q <= q + d + f.w; assign f.v = q; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic [3:0] k = 4'd5; always_ff @(posedge clk) k <= d; fi f(.w(k)); s u(.clk, .d, .f(f), .q(o)); always @(negedge clk) n <= n + f.v; endmodule
