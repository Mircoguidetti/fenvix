module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2], k [2]; always_ff @(posedge clk) begin k <= '{d, ~d}; m = k; k[0] <= m[1]; y <= m[0]; end endmodule
