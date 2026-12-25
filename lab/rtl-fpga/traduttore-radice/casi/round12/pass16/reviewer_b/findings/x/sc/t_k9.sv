module t_k9(input clk, input [3:0] a, output logic [3:0] y); parameter E = 0; logic [3:0] q = 3; generate if (E) always_ff @(posedge clk) q <= a; endgenerate assign y = q ^ a; endmodule
