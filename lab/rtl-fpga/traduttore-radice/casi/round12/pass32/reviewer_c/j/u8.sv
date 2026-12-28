module t(input clk, input [31:0] x, y, input [7:0] d, output logic [7:0] q); wire [31:0] idx = y * 32'd640 + x; always_ff @(posedge clk) if (idx == 32'd307199) q <= d; else q <= d + 1; endmodule
