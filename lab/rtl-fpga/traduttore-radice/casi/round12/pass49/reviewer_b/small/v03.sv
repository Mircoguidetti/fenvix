//T t
// bit packer: 4 symbols of 1..16 bits in a buffer
module t(input clk, input [4-1:0][15:0] s, input [4-1:0][4:0] l, output logic [4*16-1:0] o, output logic [$clog2(4*16):0] n);
 localparam N = 4; logic [N*16-1:0] b; logic [$clog2(N*16):0] p; always_comb begin b = '0; p = 0; for (int i = 0; i < N; i++) begin b |= (N*16)'(s[i] & ((17'd1 << l[i]) - 1)) << p; p += l[i] > 16 ? 16 : l[i]; end end always_ff @(posedge clk) begin o <= b; n <= p; end endmodule
