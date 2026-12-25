module t(input clk, input [2:0] p, input [7:0] d, output logic [15:0] o); logic [15:0] m; always_ff @(posedge clk) m[p*4+3 -: 4] <= d[3:0]; assign o=m; endmodule
