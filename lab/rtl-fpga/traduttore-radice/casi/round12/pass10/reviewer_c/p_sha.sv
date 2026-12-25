module p_sha(input clk, input [511:0] m, input [255:0] h, output logic [255:0] o);
 function automatic [31:0] rr(input [31:0] x, input int n); rr = (x >> n) | (x << (32 - n)); endfunction
 always_comb begin logic [31:0] w [64]; logic [31:0] a, b, c, d, e, f, g, i, t1, t2;
  for (int k = 0; k < 16; k++) w[k] = m[511 - 32*k -: 32];
  for (int k = 16; k < 64; k++) w[k] = (rr(w[k-2], 17) ^ rr(w[k-2], 19) ^ (w[k-2] >> 10)) + w[k-7] + (rr(w[k-15], 7) ^ rr(w[k-15], 18) ^ (w[k-15] >> 3)) + w[k-16];
  {a, b, c, d, e, f, g, i} = h;
  for (int k = 0; k < 64; k++) begin t1 = i + (rr(e, 6) ^ rr(e, 11) ^ rr(e, 25)) + ((e & f) ^ (~e & g)) + 32'(k * 32'h9e3779b9) + w[k]; t2 = (rr(a, 2) ^ rr(a, 13) ^ rr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c)); i = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2; end
  o = {h[255:224] + a, h[223:192] + b, h[191:160] + c, h[159:128] + d, h[127:96] + e, h[95:64] + f, h[63:32] + g, h[31:0] + i}; end
endmodule
