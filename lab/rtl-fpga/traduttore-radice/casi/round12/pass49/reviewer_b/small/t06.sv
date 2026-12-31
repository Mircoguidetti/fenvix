//T t
// barrel rotate of N bytes and byte-aligner buffer
module t(input clk, rst, input v, input [8*8-1:0] d, input [$clog2(8):0] len, output logic [8*8-1:0] o, output logic ov);
 localparam N = 8; logic [2*N*8-1:0] b, nb; logic [$clog2(N)+1:0] c, nc;
 always_comb begin nb = b; nc = c; if (nc >= N) begin nb = nb >> (N * 8); nc = nc - N; end if (v) begin nb = nb & ~({2*N*8{1'b1}} << (nc * 8)) | (2*N*8)'(d) << (nc * 8); nc = nc + len; end end
 always_ff @(posedge clk) if (rst) begin b <= 0; c <= 0; end else begin b <= nb; c <= nc; end assign o = b[N*8-1:0], ov = c >= N;
endmodule
