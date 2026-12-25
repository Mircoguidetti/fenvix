module t(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] k; initial k = 8'h5; wire [7:0] w = k + 1; initial q = 8'h1; always_ff @(posedge clk) q <= q + w; endmodule
