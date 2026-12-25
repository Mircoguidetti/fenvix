module t(input clk, input [2:0] p, input [7:0] d, output logic [15:0] o); logic [15:0] m; always_ff @(posedge clk) m[(p+6)*2 +: 2] <= d[1:0]; assign o=m; endmodule
