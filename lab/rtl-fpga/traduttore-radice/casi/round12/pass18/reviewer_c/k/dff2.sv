module t(input clk, input d, input rn, sn, output reg q); always @(posedge clk or negedge rn or negedge sn) if (!rn) q <= 0; else if (!sn) q <= 1; else q <= d; endmodule
