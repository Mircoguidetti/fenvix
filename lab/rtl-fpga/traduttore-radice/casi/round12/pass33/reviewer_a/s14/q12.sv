module t #(parameter N=4, W=5)(input clk, input [W-1:0] d, input [1:0] s, output logic [N*W-1:0] y); always_ff @(posedge clk) y[(s+1)*W-1 -: W] <= d; endmodule
