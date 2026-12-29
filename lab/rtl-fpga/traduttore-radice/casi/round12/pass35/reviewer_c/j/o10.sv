module t(input clk, input [3:0] n, input [7:0] d, output logic [7:0] y); logic [0:3][1:0] m; always @(posedge clk) begin m[n[1:0]][n[2]] <= d[0]; y <= {m[~n[1:0]], m[1][n[3]]}; end endmodule
