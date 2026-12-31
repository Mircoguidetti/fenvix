// byte packer: @N bytes at a time into a buffer of 2 @N bytes, each byte written at (n + i)
module t(input clk, rst, v, input [@N*8-1:0] d, input [$clog2(@N):0] len, output logic r, output logic [@N*8-1:0] q, output logic qv); localparam N = @N; logic [2*N*8-1:0] b, nb; logic [$clog2(N)+1:0] c, nc;
 always_comb begin r = c <= N; nb = b; nc = c; if (qv) begin nb = nb >> (N * 8); nc = nc - N; end if (v && r) begin for (int i = 0; i < N; i++) if (i < len) nb[(nc + i) * 8 +: 8] = d[i * 8 +: 8]; nc = nc + len; end end
 always_ff @(posedge clk) if (rst) begin c <= 0; b <= '0; end else begin c <= nc; b <= nb; end assign qv = c >= N, q = b[N*8-1:0]; endmodule
