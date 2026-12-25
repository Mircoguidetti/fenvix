module t(input clk, input [7:0] d, input [4:0] a, b, output logic [7:0] m[4][4], output logic [3:0][7:0] v); always_ff @(posedge clk) begin m[a][b[1:0]] <= d; v[a+1] <= d; end endmodule
