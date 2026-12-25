//C clk=2
module g_mid_500000011(input clk, input [5:0] a, b, input [2:0] s, input g, output logic [5:0] y0, y1, y2, qa, qb);
  function automatic logic [5:0] fn(input [5:0] p, input h); logic [5:0] u; if (h) u = p + 1; return h ? u : p; endfunction
  function logic [5:0] fs(input [5:0] p, input h); logic [5:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {u[0], u[5:1]}; return u; end return u & p; endfunction
  logic [5:0] t0, w0;
  assign w0 = a;
  always_comb begin : k0 automatic logic [5:0] u0; t0 = a; u0 = (b - (~b)); t0 = u0 + t0; if (s[2]) begin u0 = q0; t0 = t0 ^ u0; end t0[s[0] +: 2] = t0[s[2:1] +: 1] + 2'd1; u0 = fs((~6'(s)), g); t0 = u0 + t0; y0 = t0 + ((a >> s[1:0]) >> s[1:0]); end
  logic [5:0] t1, w1;
  assign w1 = fs(y0, g);
  always_comb begin : k1 static logic [5:0] u1; t1 = w0; case (s) 3'd1: t1 = q1; 3'd2, 3'd3: t1[0] = g; default: ; endcase t1 = fn(t1, (a < w0)); if ((q1 < y0)) begin u1 = t1; t1 = t1 ^ u1; end t1 = fn(t1, (a == a)); y1 = t1 + w1; end
  logic [5:0] t2, w2;
  assign w2 = ((b == q1) ? w1 : b);
  always_comb begin : k2 automatic logic [5:0] u2; t2 = ((b + y1) >> s[1:0]); t2[s[0] +: 2] = t2[s[2:1] +: 1] + 2'd1; u2 = (~fs(y1, g)); t2 = u2 + t2; y2 = t2 + w2; t2 = (b & (~a)); end
  logic [5:0] q0, q1; always_ff @(posedge clk) begin automatic logic [5:0] v; if (g) v = a; else v = q1; q0 <= v ^ fs((~w1), (w1 < w0)); end always_ff @(posedge clk) q1 <= ((q0 >> s[1:0]) | b);
  assign qa = q0, qb = q1;
endmodule
