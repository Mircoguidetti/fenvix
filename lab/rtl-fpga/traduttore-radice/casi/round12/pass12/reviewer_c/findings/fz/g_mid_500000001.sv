//C clk=2
module g_mid_500000001(input clk, input [3:0] a, b, input [2:0] s, input g, output logic [3:0] y0, y1, y2, y3, qa, qb);
  function automatic logic [3:0] fn(input [3:0] p, input h); logic [3:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function logic [3:0] fs(input [3:0] p, input h); logic [3:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[3:1]}; return u; end return u & p; endfunction
  logic [3:0] t0, w0;
  assign w0 = fs(q1, (4'(s) < q1));
  always_comb begin : k0 static logic [3:0] u0; t0 = q1; case (s) 3'd1: t0 = (fs(q0, g) | q0); 3'd2, 3'd3: t0[1] = s[1]; default: ; endcase if (s[0]) begin u0 = (~(~q0)); t0 = t0 ^ u0; end u0 = 4'(s); t0 = u0 + t0; u0 = (~4'(s)); t0 = u0 + t0; y0 = t0 + w0; end
  logic [3:0] t1, w1;
  assign w1 = (q0 >> s[1:0]);
  always_comb begin : k1 static logic [3:0] u1; t1 = (fs(y0, s[1]) - (g ? q0 : b)); for (int i1 = 0; i1 < 4; i1++) t1[i1] = t1[3-i1] ^ b[i1]; y1 = t1 + ((4'(s) == 4'(s)) ? (~b) : fn(q1, (w0 == q1))); end
  logic [3:0] t2, w2;
  assign w2 = y1;
  always_comb begin : k2 automatic logic [3:0] u2; t2 = (~fn(4'(s), g)); for (int i2 = 0; i2 < 4; i2++) t2[i2] = t2[3-i2] ^ a[i2]; t2[s[0] +: 2] = t2[s[2:1] +: 1] + 2'd1; y2 = t2 + q0; end
  logic [3:0] t3, w3;
  assign w3 = fs(a, s[2]);
  always_comb begin : k3 automatic logic [3:0] u3; t3 = (~q1); t3[s[0] +: 2] = t3[s[2:1] +: 1] + 2'd1; u3 = (fn(q1, s[2]) >> s[1:0]); t3 = u3 + t3; for (int i3 = 0; i3 < 4; i3++) t3[i3] = t3[3-i3] ^ a[i3]; t3 = fn(t3, (a < y0)); y3 = t3 + w3; t3 = fn(fs(4'(s), g), g); end
  logic [3:0] q0, q1; always_ff @(posedge clk) begin automatic logic [3:0] v; if (g) v = a; else v = q1; q0 <= v ^ fs((~4'(s)), (q0 == 4'(s))); end always_ff @(posedge clk) q1 <= q1;
  assign qa = q0, qb = q1;
endmodule
