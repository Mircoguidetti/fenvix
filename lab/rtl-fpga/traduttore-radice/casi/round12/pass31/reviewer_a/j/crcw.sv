module crcw(input clk, rst, input v, last, input [31:0] d, output logic [7:0] good);
  logic [31:0] c, n;
  always_comb begin n = c; for (int i = 0; i < 32; i++) n = (n[0] ^ d[i]) ? (n >> 1) ^ 32'hEDB88320 : n >> 1; end
  always_ff @(posedge clk) if (rst) begin c <= '1; good <= 0; end else if (v) begin c <= last ? '1 : n; if (last && n == 32'hDEBB20E3) good <= good + 8'd1; end
endmodule
