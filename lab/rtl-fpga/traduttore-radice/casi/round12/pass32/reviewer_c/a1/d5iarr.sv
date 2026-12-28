module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o); logic [1:0] w = 2'b11; s u[1:0](.clk, .d(d), .q(w)); assign o = w; endmodule
