module t(input clk, input [31:0] a, input [4:0] s, input [7:0] d, output logic [7:0] q); wire [31:0] p = a << s; always_ff @(posedge clk) if (p == 32'h12340000) q <= d; else q <= d + 1; endmodule
