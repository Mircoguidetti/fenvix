module s(input clk, input e = 1'b1, output logic q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input [3:0] d, output o, o2); logic k = 1'b0; s u(.clk, .e(k), .q(o)); assign o2 = u.e; endmodule
