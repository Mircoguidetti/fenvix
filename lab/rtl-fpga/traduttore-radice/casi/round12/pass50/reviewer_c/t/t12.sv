// CRC32/scrambler of N bits in a function with loop bit by bit, data swap, residue check
module t12 #(parameter int N = `ifdef SZ `SZ `else 64 `endif) (input logic clk, rst_n, input logic v, sop, input logic [N-1:0] d, input logic [$clog2(N/8):0] nb, output logic [31:0] crc, output logic [N-1:0] s);
  function automatic logic [31:0] nx(input logic [31:0] c, input logic [N-1:0] x, input logic [$clog2(N/8):0] n); nx = c; for (int i = 0; i < N / 8; i++) if (i < n) for (int b = 0; b < 8; b++) nx = {nx[30:0], 1'b0} ^ (32'h04C11DB7 & {32{nx[31] ^ x[8*i+b]}}); endfunction
  function automatic logic [57:0] sc(input logic [57:0] l, input logic [N-1:0] x, output logic [N-1:0] y); for (int i = 0; i < N; i++) begin y[i] = x[i] ^ l[38] ^ l[57]; l = {l[56:0], y[i]}; end return l; endfunction
  logic [57:0] st; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin crc <= '1; st <= '1; s <= '0; end else if (v) begin automatic logic [N-1:0] q; crc <= nx(sop ? '1 : crc, d, nb); st <= sc(st, d, q); s <= q; end
endmodule
