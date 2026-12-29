module s(input clk, output logic q); logic e; always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input [3:0] d, output o); logic k; always_ff @(posedge clk) k <= d[0]; s u(.clk, .q(o)); assign u.e = k; endmodule
