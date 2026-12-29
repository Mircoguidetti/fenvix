module ecc #(parameter int K=64, R=8) (input logic clk, input logic [K-1:0] d, input logic [K+R-1:0] flip, output logic [K-1:0] q, output logic ce, ue, output logic [31:0] crc);
  function automatic logic [R-2:0][K-1:0] gen(); logic [R-2:0][K-1:0] h; int c; c = 0; h='0; for (int p=1; c<K; p++) if ((p & (p-1)) != 0) begin for (int j=0;j<R-1;j++) h[j][c] = p[j]; c++; end return h; endfunction
  localparam logic [R-2:0][K-1:0] H = gen();
  function automatic logic [R-1:0] enc(input logic [K-1:0] x); for (int j=0;j<R-1;j++) enc[j] = ^(x & H[j]); enc[R-1] = ^x ^ ^enc[R-2:0]; endfunction
  function automatic logic [31:0] crc32(logic [31:0] c, logic [K-1:0] x); for (int i=0;i<K;i++) c = (c >> 1) ^ ({32{c[0]^x[i]}} & 32'hEDB88320); return c; endfunction
  logic [K+R-1:0] w; logic [R-1:0] syn; logic [K-1:0] fix; 
  assign w = {enc(d), d} ^ flip;
  always_comb begin syn = enc(w[K-1:0]) ^ w[K+:R]; for (int i=0;i<K;i++) begin logic [R-2:0] col; for (int j=0;j<R-1;j++) col[j]=H[j][i]; fix[i] = syn[R-2:0]==col; end end
  wire par = ^w;
  always_ff @(posedge clk) begin q <= w[K-1:0] ^ (par ? fix : '0); ce <= par; ue <= ~par & |syn[R-2:0]; crc <= crc32(crc, d); end
endmodule
