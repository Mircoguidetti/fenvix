module t(input clk, rst, input [95:0] a, b, input [6:0] n, input ld, sh, output logic [95:0] s, d, output logic lt, ltu, eq, output logic [6:0] lz, output logic [127:0] rot, output logic signed [70:0] sx);
  always_comb begin {lt, ltu, eq} = {$signed(a) < $signed(b), a < b, a == b}; s = a + b; d = a - b; lz = 96; for (int i = 0; i < 96; i++) if (a[i]) lz = 7'(95 - i); end
  always_ff @(posedge clk) if (rst) begin rot <= 128'd1; sx <= -1; end else if (ld) begin rot <= {a[31:0], b}; sx <= $signed(a[40:0]); end else if (sh) begin rot <= (rot << n) | (rot >> (128 - n)); sx <= sx >>> n[2:0]; end
endmodule
