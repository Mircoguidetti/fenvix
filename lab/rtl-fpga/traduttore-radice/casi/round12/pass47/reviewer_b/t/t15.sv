// 512 bit aes round by 4 blocks: sbox as a function with a case of 256 written by a formula at elaboration, shift rows, mix columns
module t15 (input logic clk, input logic [3:0][127:0] d, k, input logic last, output logic [3:0][127:0] q);
  function automatic logic [7:0] xt(input logic [7:0] x); return {x[6:0], 1'b0} ^ (x[7] ? 8'h1b : 8'h0); endfunction
  function automatic logic [7:0] mul(input logic [7:0] a, b); mul = 0; for (int i = 7; i >= 0; i--) mul = xt(mul) ^ (b[i] ? a : 8'h0); endfunction
  typedef logic [255:0][7:0] tb_t; function automatic tb_t mk(); for (int i = 0; i < 256; i++) begin logic [7:0] x, r; x = i[7:0]; r = 1; for (int j = 0; j < 7; j++) begin x = mul(x, x); r = mul(r, x); end mk[i] = r ^ {r[6:0], r[7]} ^ {r[5:0], r[7:6]} ^ {r[4:0], r[7:5]} ^ {r[3:0], r[7:4]} ^ 8'h63; end endfunction
  localparam tb_t SB = mk();
  function automatic logic [127:0] rnd(input logic [127:0] s, k, input logic l); logic [15:0][7:0] a, b, c; a = s; for (int i = 0; i < 16; i++) b[15-i] = SB[a[15 - ((i + 4 * (i % 4)) % 16)]]; for (int j = 0; j < 4; j++) for (int i = 0; i < 4; i++) c[15-(4*j+i)] = xt(b[15-(4*j+i)]) ^ xt(b[15-(4*j+(i+1)%4)]) ^ b[15-(4*j+(i+1)%4)] ^ b[15-(4*j+(i+2)%4)] ^ b[15-(4*j+(i+3)%4)]; return (l ? b : c) ^ k; endfunction
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) q[i] <= rnd(d[i], k[i], last);
endmodule
