module t(input clk, input [7:0] d, output logic [31:0] o);
localparam B0 = 8'd1;
localparam B1 = B0 ^ (B0 << 1) ^ (B0 >> 3);
localparam B2 = B1 ^ (B1 << 1) ^ (B1 >> 3);
localparam B3 = B2 ^ (B2 << 1) ^ (B2 >> 3);
localparam B4 = B3 ^ (B3 << 1) ^ (B3 >> 3);
localparam B5 = B4 ^ (B4 << 1) ^ (B4 >> 3);
localparam B6 = B5 ^ (B5 << 1) ^ (B5 >> 3);
localparam B7 = B6 ^ (B6 << 1) ^ (B6 >> 3);
localparam B8 = B7 ^ (B7 << 1) ^ (B7 >> 3);
localparam B9 = B8 ^ (B8 << 1) ^ (B8 >> 3);
localparam B10 = B9 ^ (B9 << 1) ^ (B9 >> 3);
localparam B11 = B10 ^ (B10 << 1) ^ (B10 >> 3);
localparam B12 = B11 ^ (B11 << 1) ^ (B11 >> 3);
localparam T = {B11, B12}; always_ff @(posedge clk) o <= o ^ T ^ d; endmodule