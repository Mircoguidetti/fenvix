module sha #(parameter R=SIZE)(input logic clk, v, input logic [511:0] m, input logic [255:0] h, output logic [255:0] q);
  function automatic logic [31:0] rr(logic [31:0] x, int n); return (x >> n) | (x << (32 - n)); endfunction
  function automatic logic [31:0] kf(int i); logic [31:0] k; k = 32'h428a2f98; for (int j = 0; j < i; j++) k = {k[26:0], k[31:27]} * 32'd5 + 32'he6546b64; return k; endfunction
  logic [31:0] w [64]; logic [31:0] a, b, c, d, e, f, g, hh, t1, t2;
  always_comb begin for (int i = 0; i < 16; i++) w[i] = m[511 - 32*i -: 32]; for (int i = 16; i < 64; i++) w[i] = i < R ? w[i-16] + (rr(w[i-15], 7) ^ rr(w[i-15], 18) ^ (w[i-15] >> 3)) + w[i-7] + (rr(w[i-2], 17) ^ rr(w[i-2], 19) ^ (w[i-2] >> 10)) : '0;
    {a, b, c, d, e, f, g, hh} = h; for (int i = 0; i < R; i++) begin t1 = hh + (rr(e, 6) ^ rr(e, 11) ^ rr(e, 25)) + ((e & f) ^ (~e & g)) + kf(i) + w[i]; t2 = (rr(a, 2) ^ rr(a, 13) ^ rr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c)); hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2; end end
  always_ff @(posedge clk) if (v) q <= {a, b, c, d, e, f, g, hh};
endmodule
