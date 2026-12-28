module t(input clk, input [7:0] w, h, input [15:0] n, input [7:0] d, output logic [7:0] q); wire [15:0] area = w * h; always_ff @(posedge clk) if (n == area) q <= d; else q <= d + 1; endmodule
