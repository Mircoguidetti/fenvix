module t(input clk, input [3:0] a, output logic [3:0] y); logic [1:0][1:0] x [2]; always_ff @(posedge clk) begin x[a[0]][a[1]] <= a[3:2]; end assign y = {x[0][1], x[1][a[0]]}; endmodule
