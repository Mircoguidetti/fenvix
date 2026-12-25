module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [8:1] m; always_ff @(posedge clk) m[p] <= d[0]; assign o=m; endmodule
