module t(input clk, input [7:0] d, output logic [7:0] o); logic [1:0][3:0] a [2]; always_ff @(posedge clk) begin a[d[0]][d[1]] <= d[7:4]; end assign o = {a[0][1], a[1][0]}; endmodule
