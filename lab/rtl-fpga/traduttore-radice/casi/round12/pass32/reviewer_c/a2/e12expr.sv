module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] k = 4'd5; logic [3:0] w = k + 1; s u(.clk, .d, .q(w)); assign o = w; endmodule
