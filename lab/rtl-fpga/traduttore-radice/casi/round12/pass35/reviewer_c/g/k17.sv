module t(input clk, input [3:0] a, output logic [3:0] y); parameter real R = 2.5; localparam int K = int'(R * 2); always_ff @(posedge clk) y <= a + K; endmodule
