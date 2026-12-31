module t(input clk, input [1:0] r, input [2:0] i, input d, output logic [2:0][4:0] v);
 always_ff @(posedge clk) v[r][i] <= d;
endmodule
