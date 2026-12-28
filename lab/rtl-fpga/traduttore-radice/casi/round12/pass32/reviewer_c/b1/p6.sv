module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input en, input [3:0] d, output logic [7:0] o); logic [7:0] w = 8'hd5; s u(.clk, .d, .q(w[3:0])); always_ff @(posedge clk) if (en) w[7:4] <= d + 1; assign o = w; endmodule
