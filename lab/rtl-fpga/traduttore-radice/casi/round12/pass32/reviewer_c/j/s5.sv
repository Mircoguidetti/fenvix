module t(input clk, input [31:0] a, b, c, input [7:0] d, output logic [7:0] q); wire [31:0] p = a & b & c; always_ff @(posedge clk) if (p == 32'h00f0f00f) q <= d; else q <= d + 1; endmodule
