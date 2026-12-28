module s(input clk, input [3:0] d, output logic [3:0] q [4]); always_ff @(posedge clk) q[d[1:0]] <= d; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] w [4]; initial for (int i = 0; i < 4; i++) w[i] = i + 3; s u(.clk, .d, .q(w)); assign o = w[d[3:2]]; endmodule
