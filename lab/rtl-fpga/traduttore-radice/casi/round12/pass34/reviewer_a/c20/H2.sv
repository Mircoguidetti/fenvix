module t(input clk, input [2:0] a, b, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:7]; wire [7:0] w = m[b] ^ 8'h5a; always @(posedge clk) begin m[a] = d; q <= w; end endmodule
