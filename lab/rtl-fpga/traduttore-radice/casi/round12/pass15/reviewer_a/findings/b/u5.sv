module t(input clk, input [3:0] q, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [8:1] m; always_ff @(posedge clk) m[q+2] <= d[0]; assign o=m; endmodule
