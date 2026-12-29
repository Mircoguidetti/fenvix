module t(input clk, input [7:0] d, input [1:0] a, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[2'(i)] <= d + 8'(i); assign o = m[a]; endmodule
