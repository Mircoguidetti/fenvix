module t(input clk, input [2:0] p,r, input [7:0] d, output logic [63:0] o); logic [7:0][7:0] m; always_ff @(posedge clk) m[p][r+1] <= d[0]; assign o=m; endmodule
