module s(input clk, input [1:0] d, output logic [1:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o); logic x = 1'b1, y = 1'b0; s u(.clk, .d, .q({x, y})); assign o = {x, y}; endmodule
