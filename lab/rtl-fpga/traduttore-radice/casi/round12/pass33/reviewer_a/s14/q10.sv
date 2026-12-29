module t #(parameter N=3, W=5)(input clk, input [N*W-1:0] d, input [1:0] s, output logic [W-1:0] y); always_ff @(posedge clk) if (s < N) y <= d[s*W +: W]; endmodule
