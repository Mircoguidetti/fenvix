//C clk=2
module g_mid_500002020(input clk, input [3:0] a, b, input [2:0] s, input g, output logic [3:0] y0, y1, y2, qa, qb);
  function automatic logic [3:0] fn(input [3:0] p, input h); logic [3:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function automatic logic [3:0] fs(input [3:0] p, input h); logic [3:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[3:1]}; return u; end return u & p; endfunction
  logic [3:0] t0, w0;
  assign w0 = q0;
  always_comb begin : k0 automatic logic [3:0] u0; t0 = ((b == 4'(s)) ? fn(q0, (b == q0)) : fn(a, g)); y0 = b; t0 = y0 ^ a; y0 = t0 + ((q1 == a) ? ((q1 == q0) ? q1 : b) : (g ? a : b)); end
  logic [3:0] t1, w1;
  assign w1 = y0;
  always_comb begin : k1 static logic [3:0] u1; t1 = ((y0 >> s[1:0]) >> s[1:0]); for (int i1 = 0; i1 < 4; i1++) t1[i1] = t1[3-i1] ^ a[i1]; y1 = t1 + (~(a ^ q0)); t1 = (q0 + fs(a, (a < q0))); end
  logic [3:0] t2, w2;
  assign w2 = fn(y1, (a < t2));
  always_comb begin : k2 static logic [3:0] u2; t2 = q1; u2 = b; t2 = u2 + t2; for (int i2 = 0; i2 < 3; i2++) begin if (a[i2]) break; t2 = t2 + 1; end y2 = t2 + w2; t2 = y1; end
  logic [3:0] q0, q1; always_ff @(posedge clk) begin automatic logic [3:0] v; if (g) v = a; else v = q1; q0 <= v ^ q0; end always_ff @(posedge clk) q1 <= fs((~a), g);
  assign qa = q0, qb = q1;
endmodule
