//C clk=2
module g_mid_500002008(input clk, input [5:0] a, b, input [2:0] s, input g, output logic [5:0] y0, y1, y2, qa, qb);
  function automatic logic [5:0] fn(input [5:0] p, input h); logic [5:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function automatic logic [5:0] fs(input [5:0] p, input h); logic [5:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[5:1]}; return u; end return u & p; endfunction
  logic [5:0] t0, w0;
  assign w0 = (t0 >> s[1:0]);
  always_comb begin : k0 automatic logic [5:0] u0; t0 = (~6'(s)); t0[s[0] +: 2] = t0[s[2:1] +: 1] + 2'd1; t0 = fn(t0, (b == a)); for (int i0 = 0; i0 < 6; i0++) t0[i0] = t0[5-i0] ^ b[i0]; y0 = t0 + w0; t0 = ((a >> s[1:0]) >> s[1:0]); end
  logic [5:0] t1, w1;
  assign w1 = q1;
  always_comb begin : k1 automatic logic [5:0] u1; t1 = q1; for (int i1 = 0; i1 < 6; i1++) t1[i1] = t1[5-i1] ^ b[i1]; t1 = fn(t1, s[0]); y1 = t1 + w1; end
  logic [5:0] t2, w2;
  assign w2 = (~y1);
  always_comb begin : k2 static logic [5:0] u2; t2 = y0; u2 = a; t2 = u2 + t2; for (int i2 = 0; i2 < 3; i2++) begin if (b[i2]) break; t2 = t2 + 1; end y2 = t2 + w2; t2 = fs((y1 >> s[1:0]), g); end
  logic [5:0] q0, q1; always_ff @(posedge clk) begin automatic logic [5:0] v; if (g) v = a; else v = q1; q0 <= v ^ (~fn(q1, (q1 == y0))); end always_ff @(posedge clk) q1 <= y2;
  assign qa = q0, qb = q1;
endmodule
