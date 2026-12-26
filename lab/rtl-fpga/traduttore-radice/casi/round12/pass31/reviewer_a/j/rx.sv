module rx(input clk, rst, input v, last, input [7:0] d, output logic ok, output logic [7:0] good, bad);
  logic [31:0] c, n;
  always_comb begin n = c ^ d; for (int i = 0; i < 8; i++) n = n[0] ? (n >> 1) ^ 32'hEDB88320 : n >> 1; end
  always_ff @(posedge clk) if (rst) begin c <= '1; ok <= 0; good <= 0; bad <= 0; end else if (v) begin
     c <= last ? '1 : n; ok <= last && n == 32'hDEBB20E3;
     if (last) begin if (n == 32'hDEBB20E3) good <= good + 8'd1; else bad <= bad + 8'd1; end end
endmodule
