//C clk=2
module g_mid_500000006(input clk, input [7:0] a, b, input [2:0] s, input g, output logic [7:0] y0, y1, y2, y3, qa, qb);
  function automatic logic [7:0] fn(input [7:0] p, input h); logic [7:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function logic [7:0] fs(input [7:0] p, input h); logic [7:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[7:1]}; return u; end return u & p; endfunction
  logic [7:0] t0, w0;
  assign w0 = q1;
  always_comb begin : k0 automatic logic [7:0] u0; t0 = ((q1 < q0) ? 8'(s) : (b >> s[1:0])); t0 = fn(t0, s[0]); for (int i0 = 0; i0 < 8; i0++) t0[i0] = t0[7-i0] ^ b[i0]; y0 = fn((g ? q0 : q0), g); t0 = y0 ^ fs(fs(q1, (8'(s) < b)), s[0]); if ((b < a)) t0[7:4] = 4'((~(b - q0))); y0 = t0 + w0; end
  logic [7:0] t1, w1;
  assign w1 = fs(t1, (8'(s) < y0));
  always_comb begin : k1 static logic [7:0] u1; t1 = ((y0 >> s[1:0]) | fs(q0, s[0])); u1 = w0; t1 = u1 + t1; y1 = t1 + b; t1 = (8'(s) >> s[1:0]); end
  logic [7:0] t2, w2;
  assign w2 = (g ? q0 : b);
  always_comb begin : k2 automatic logic [7:0] u2; t2 = fn(q0, g); if ((a < 8'(s))) begin u2 = fn((8'(s) >> s[1:0]), (b < t2)); t2 = t2 ^ u2; end y2 = t2 + w2; t2 = b; end
  logic [7:0] t3, w3;
  assign w3 = fn(t3, (w0 == q0));
  always_comb begin : k3 automatic logic [7:0] u3; t3 = (fs(y1, s[1]) | ((y2 == y0) ? 8'(s) : y0)); for (int i3 = 0; i3 < 8; i3++) t3[i3] = t3[7-i3] ^ a[i3]; if (g) begin u3 = ((t3 < a) ? (q1 - q0) : (~q1)); t3 = t3 ^ u3; end case (s) 3'd1: t3 = q0; 3'd2, 3'd3: t3[3] = s[0]; default: ; endcase y3 = t3 + w3; t3 = (g ? (y2 + y0) : (q1 >> s[1:0])); end
  logic [7:0] q0, q1; always_ff @(posedge clk) begin automatic logic [7:0] v; if (g) v = a; else v = q1; q0 <= v ^ y0; end always_ff @(posedge clk) q1 <= q1;
  assign qa = q0, qb = q1;
endmodule
