module m1(input clk, input [31:0][7:0] d, input [255:0] k, output logic [31:0][15:0] q, output logic [255:0] h);
 function automatic logic [31:0][15:0] mm(input [31:0][7:0] d, input [255:0] k);
  logic [31:0][15:0] acc; acc = '0;
  for (int i = 0; i < 32; i++) for (int j = 0; j < 32; j++) acc[i ^ (j & 0)] = acc[i] + 16'(d[j]) * 16'(k[((i * 7 + j) % 32) * 8 +: 8]);
  return acc;
 endfunction
 function automatic logic [255:0] sbox(input [255:0] s, input [255:0] k);
  logic [255:0] t; t = s;
  for (int r = 0; r < 24; r++) for (int i = 0; i < 256; i++) t[(i + 1) % 256] = t[i] ^ k[(i + r) % 256];
  return t;
 endfunction
 always_ff @(posedge clk) begin q <= mm(d, k); h <= sbox(h, k); end
endmodule
