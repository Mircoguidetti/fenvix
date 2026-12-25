//C clk=2
module g_mid_500003020(input clk, input [5:0] a, b, input [2:0] s, input g, output logic [5:0] y0, y1, y2, qa, qb);
  function automatic logic [5:0] fn(input [5:0] p, input h); logic [5:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function automatic logic [5:0] fs(input [5:0] p, input h); logic [5:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[5:1]}; return u; end return u & p; endfunction
  logic [5:0] t0, w0;
  assign w0 = t0;
  always_comb begin : k0 automatic logic [5:0] u0; t0 = q1; y0 = (~q0); t0 = y0 ^ fs((g ? b : q0), (q0 < b)); t0[s[0] +: 2] = t0[s[2:1] +: 1] + 2'd1; case (s) 3'd1: t0 = (fs(6'(s), (q1 == q1)) >> s[1:0]); 3'd2, 3'd3: t0[3] = (a == q0); default: ; endcase y0 = t0 + w0; t0 = 6'(s); end
  logic [5:0] t1, w1;
  assign w1 = fs(w0, s[2]);
  always_comb begin : k1 automatic logic [5:0] u1; t1 = ((y0 == y0) ? (a + q0) : ((q1 < a) ? b : w0)); for (int i1 = 0; i1 < 6; i1++) t1[i1] = t1[5-i1] ^ a[i1]; y1 = (fn(t1, (a == q0)) - w0); t1 = y1 ^ fs(w0, g); for (int i1 = 0; i1 < 6; i1++) t1[i1] = t1[5-i1] ^ b[i1]; y1 = t1 + w1; end
  logic [5:0] t2, w2;
  assign w2 = y1;
  always_comb begin : k2 static logic [5:0] u2; t2 = (~fs(a, g)); for (int i2 = 0; i2 < 3; i2++) begin if (a[i2]) break; t2 = t2 + 1; end y2 = t2 + w2; end
  logic [5:0] q0, q1; always_ff @(posedge clk) begin automatic logic [5:0] v; if (g) v = a; else v = q1; q0 <= v ^ b; end always_ff @(posedge clk) q1 <= y0;
  assign qa = q0, qb = q1;
endmodule
