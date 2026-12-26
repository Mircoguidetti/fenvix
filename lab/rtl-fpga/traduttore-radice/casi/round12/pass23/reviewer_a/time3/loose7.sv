module t(input clk, input [7:0] d, output logic [31:0] o);
localparam B0 = 8'd1;
localparam B1 = B0 ^ (B0 << 1) ^ (B0 >> 3) ^ (B0 * 8'd3) ^ (B0 + 8'd7) ^ ~B0 ^ (B0 << 5);
localparam B2 = B1 ^ (B1 << 1) ^ (B1 >> 3) ^ (B1 * 8'd3) ^ (B1 + 8'd7) ^ ~B1 ^ (B1 << 5);
localparam B3 = B2 ^ (B2 << 1) ^ (B2 >> 3) ^ (B2 * 8'd3) ^ (B2 + 8'd7) ^ ~B2 ^ (B2 << 5);
localparam B4 = B3 ^ (B3 << 1) ^ (B3 >> 3) ^ (B3 * 8'd3) ^ (B3 + 8'd7) ^ ~B3 ^ (B3 << 5);
localparam B5 = B4 ^ (B4 << 1) ^ (B4 >> 3) ^ (B4 * 8'd3) ^ (B4 + 8'd7) ^ ~B4 ^ (B4 << 5);
localparam B6 = B5 ^ (B5 << 1) ^ (B5 >> 3) ^ (B5 * 8'd3) ^ (B5 + 8'd7) ^ ~B5 ^ (B5 << 5);
localparam B7 = B6 ^ (B6 << 1) ^ (B6 >> 3) ^ (B6 * 8'd3) ^ (B6 + 8'd7) ^ ~B6 ^ (B6 << 5);
localparam B8 = B7 ^ (B7 << 1) ^ (B7 >> 3) ^ (B7 * 8'd3) ^ (B7 + 8'd7) ^ ~B7 ^ (B7 << 5);
localparam B9 = B8 ^ (B8 << 1) ^ (B8 >> 3) ^ (B8 * 8'd3) ^ (B8 + 8'd7) ^ ~B8 ^ (B8 << 5);
localparam B10 = B9 ^ (B9 << 1) ^ (B9 >> 3) ^ (B9 * 8'd3) ^ (B9 + 8'd7) ^ ~B9 ^ (B9 << 5);
localparam B11 = B10 ^ (B10 << 1) ^ (B10 >> 3) ^ (B10 * 8'd3) ^ (B10 + 8'd7) ^ ~B10 ^ (B10 << 5);
localparam B12 = B11 ^ (B11 << 1) ^ (B11 >> 3) ^ (B11 * 8'd3) ^ (B11 + 8'd7) ^ ~B11 ^ (B11 << 5);
localparam T = {B11, B12}; always_ff @(posedge clk) o <= o ^ T ^ d; endmodule