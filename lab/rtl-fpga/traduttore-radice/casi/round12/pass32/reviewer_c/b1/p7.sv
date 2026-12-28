module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input en, input [3:0] d, output logic [7:0] o); struct packed {logic [3:0] a, b;} w = 8'hd5; s u(.clk, .d, .q(w.b)); always_latch if (en) w.a = d; assign o = w; endmodule
