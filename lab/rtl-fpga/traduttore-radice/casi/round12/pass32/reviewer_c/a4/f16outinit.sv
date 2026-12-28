module s(input clk, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] a, output [3:0] o); logic [3:0] w; initial w = 4'd6; s u(.clk, .d(a), .q(w)); logic [3:0] r; initial r = w; always_ff @(posedge clk) r <= r + 1; assign o = r; endmodule
