module p7(input clk, input [7:0] d, input [2:0] k, output logic [31:0] q, output logic [7:0] r);
  logic [7:0] m[4]; logic [7:0] n[4][2];
  always_ff @(posedge clk) begin int j; j = k; for (int i = 0; i < 4; i++) begin m[i][3:0] <= i == 0 ? d[3:0] : m[i-1][7:4]; m[i][j[2:0]] <= d[i]; n[i][j[0]] <= m[i] ^ n[3-i][0]; j++; end r <= n[k[1:0]][1]; end
  assign q = {m[3],m[2],m[1],m[0]};
endmodule
