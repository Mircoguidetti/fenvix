module t(input clk, input [7:0] a [4], input [1:0] s, output logic [7:0] y [2]); always_ff @(posedge clk) begin y[0]<=a[s]; y[1]<=y[0]; end endmodule
