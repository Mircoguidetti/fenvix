//C clk=2
module g_mid_500008012(input clk, input [3:0] a, b, input [2:0] s, input g, output logic [3:0] y0, y1, y2, y3, qa, qb);
  function automatic logic [3:0] fn(input [3:0] p, input h); logic [3:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function automatic logic [3:0] fs(input [3:0] p, input h); logic [3:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[3:1]}; return u; end return u & p; endfunction
  logic [3:0] t0, w0;
  assign w0 = (q1 ^ t0);
  always_comb begin : k0 automatic logic [3:0] u0; t0 = (~fs(b, g)); y0 = a; t0 = y0 ^ fn(fs(q0, (q1 < a)), (4'(s) < 4'(s))); t0[s[0] +: 2] = t0[s[2:1] +: 1] + 2'd1; for (int i0 = 0; i0 < 4; i0++) t0[i0] = t0[3-i0] ^ b[i0]; if ((q0 < a)) begin u0 = ((b == 4'(s)) ? (4'(s) + a) : 4'(s)); t0 = t0 ^ u0; end y0 = t0 + w0; t0 = q1; end
  logic [3:0] t1, w1;
  assign w1 = fn(a, (4'(s) < q1));
  always_comb begin : k1 automatic logic [3:0] u1; t1 = (~q1); u1 = ((g ? t1 : q0) - fs(y0, (b == b))); t1 = u1 + t1; case (s) 3'd1: t1 = t1; 3'd2, 3'd3: t1[2] = s[2]; default: ; endcase y1 = t1 + w1; t1 = a; end
  logic [3:0] t2, w2;
  assign w2 = fn(w1, (q1 < a));
  always_comb begin : k2 static logic [3:0] u2; t2 = fs(b, g); for (int i2 = 0; i2 < 3; i2++) begin if (a[i2]) break; t2 = t2 + 1; end if (s[2]) t2[3:2] = 2'((~fs(b, g))); y2 = t2 + y1; end
  logic [3:0] t3, w3;
  assign w3 = (~y1);
  always_comb begin : k3 automatic logic [3:0] u3; t3 = y0; if ((q0 < q0)) t3[3:2] = 2'(((~b) | (g ? 4'(s) : b))); y3 = t3 + fn((~b), (w1 == w1)); t3 = (s[2] ? q1 : ((w1 < 4'(s)) ? a : 4'(s))); end
  logic [3:0] q0, q1; always_ff @(posedge clk) begin automatic logic [3:0] v; if (g) v = a; else v = q1; q0 <= v ^ ((s[0] ? 4'(s) : y0) - (w3 + 4'(s))); end always_ff @(posedge clk) q1 <= fn(fs(q0, (a < q1)), (w2 == q0));
  assign qa = q0, qb = q1;
endmodule
