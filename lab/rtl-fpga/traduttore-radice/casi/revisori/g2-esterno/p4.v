module t(input clk, input [1:0] s, input [7:0] x, output [7:0] z); logic [1:0][3:0] m; always_ff @(posedge clk) begin m[1] <= x[3:0]; m[0] <= m[1]; end assign z = m; endmodule
