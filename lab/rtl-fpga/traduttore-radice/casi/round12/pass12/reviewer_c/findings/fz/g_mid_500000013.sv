//C clk=2
module g_mid_500000013(input clk, input [5:0] a, b, input [2:0] s, input g, output logic [5:0] y0, y1, y2, qa, qb);
  function automatic logic [5:0] fn(input [5:0] p, input h); logic [5:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function logic [5:0] fs(input [5:0] p, input h); logic [5:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[5:1]}; return u; end return u & p; endfunction
  logic [5:0] t0, w0;
  assign w0 = 6'(s);
  always_comb begin : k0 automatic logic [5:0] u0; t0 = fn((~a), (a < q1)); for (int i0 = 0; i0 < 6; i0++) t0[i0] = t0[5-i0] ^ a[i0]; y0 = t0 + fn((b + q1), (q0 == a)); end
  logic [5:0] t1, w1;
  assign w1 = (a >> s[1:0]);
  always_comb begin : k1 static logic [5:0] u1; t1 = q1; u1 = (fn(q1, (y0 < y0)) ^ fs(a, s[1])); t1 = u1 + t1; for (int i1 = 0; i1 < 6; i1++) t1[i1] = t1[5-i1] ^ a[i1]; t1 = fn(t1, (q0 < q1)); y1 = t1 + w1; t1 = b; end
  logic [5:0] t2, w2;
  assign w2 = fn(w1, s[0]);
  always_comb begin : k2 automatic logic [5:0] u2; t2 = ((a >> s[1:0]) >> s[1:0]); u2 = fn((w1 >> s[1:0]), (w1 < y1)); t2 = u2 + t2; case (s) 3'd1: t2 = (q1 ^ fs(q0, (b == y0))); 3'd2, 3'd3: t2[2] = (b < y1); default: ; endcase y2 = t2 + w2; end
  logic [5:0] q0, q1; always_ff @(posedge clk) begin automatic logic [5:0] v; if (g) v = a; else v = q1; q0 <= v ^ fs((s[1] ? y1 : q1), g); end always_ff @(posedge clk) q1 <= (~(~6'(s)));
  assign qa = q0, qb = q1;
endmodule
