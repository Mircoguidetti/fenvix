module crc(input clk, rst, input v, last, input [7:0] d, input [31:0] exp, output logic ok, bad, output logic [7:0] nok);
  logic [31:0] c, n;
  always_comb begin n = c ^ d; for (int i = 0; i < 8; i++) n = n[0] ? (n >> 1) ^ 32'hEDB88320 : n >> 1; end
  always_ff @(posedge clk) if (rst) begin c <= '1; ok <= 0; bad <= 0; nok <= 0; end else if (v) begin
     c <= last ? '1 : n; ok <= last && n == ~exp; bad <= last && n != ~exp; if (last && ~n == exp) nok <= nok + 1; end
endmodule
