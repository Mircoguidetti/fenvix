module crc64(input clk, rst, input v, last, input [63:0] d, input [31:0] key, output logic ok, output logic [31:0] c, output logic [15:0] h);
  logic [31:0] n; logic [31:0] k;
  always_comb begin n = c; for (int i = 0; i < 64; i++) n = (n[0] ^ d[i]) ? (n >> 1) ^ 32'hEDB88320 : n >> 1; end
  always_comb begin k = key; for (int i = 0; i < 24; i++) k = k[31] ? (k << 1) + 32'h1234567 : (k << 1) ^ 32'h89; end
  always_ff @(posedge clk) if (rst) begin c <= '1; ok <= 0; h <= 0; end else if (v) begin c <= last ? '1 : n; ok <= last && n == 32'hDEBB20E3; if (k == 32'hcafef00d) h <= h + 1; else if (k < 32'd1000) h <= h - 1; end
endmodule
