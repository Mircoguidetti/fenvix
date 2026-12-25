module t(input clk, input [2:0] p, input [7:0] d, output logic [15:8] o); logic [15:8] m; always_ff @(posedge clk) m[p+10] <= d[0]; assign o=m; endmodule
