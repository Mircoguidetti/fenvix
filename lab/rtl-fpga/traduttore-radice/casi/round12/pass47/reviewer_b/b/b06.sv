// float16 add/sub with leading zeros, round to nearest even, subnormals; and int to float
module b06 (input logic clk, input logic [15:0] a, b, input logic sub, output logic [15:0] y, output logic [15:0] f, input logic signed [15:0] i);
  typedef struct packed {logic s; logic [4:0] e; logic [9:0] m;} fp_t;
  function automatic logic [4:0] clz(input logic [15:0] x); clz = 16; for (int k = 15; k >= 0; k--) if (x[k]) begin clz = 5'(15 - k); break; end endfunction
  function automatic fp_t add(fp_t x, fp_t y); fp_t l, s, r; logic [4:0] d; logic [14:0] ml, ms; logic [15:0] t; logic st; logic [4:0] z; int e;
    if (x[14:0] >= y[14:0]) begin l = x; s = y; end else begin l = y; s = x; end
    d = (l.e == 0 ? 5'd1 : l.e) - (s.e == 0 ? 5'd1 : s.e); ml = {1'b0, |l.e, l.m, 3'b0}; ms = {1'b0, |s.e, s.m, 3'b0};
    st = 0; for (int k = 0; k < 15; k++) if (k < d) st |= ms[k]; ms = ms >> d; ms[0] |= st;
    t = l.s ^ s.s ? 16'(ml) - 16'(ms) : 16'(ml) + 16'(ms); e = l.e == 0 ? 1 : int'(l.e);
    z = clz(t); if (z < 2) begin t = {1'b0, t[15:2], |t[1:0]} ; t = 16'(t << 1) | 16'(t[0]); e++; end else if (32'(z) - 2 < e) begin t <<= z - 2; e -= 32'(z) - 2; end else begin t <<= e - 1; e = 0; end
    if (t[2] && (|t[1:0] || t[3])) begin t += 16'd8; if (t[14]) begin t >>= 1; e++; end else if (e == 0 && t[13]) e = 1; end
    r = '{s: l.s, e: e >= 31 ? '1 : 5'(e), m: e >= 31 ? '0 : t[12:3]}; if (&l.e) r = '{l.s, '1, (|l.m || &s.e && l.s != s.s) ? 10'h200 : '0}; else if (t == 0) r = '0; return r; endfunction
  always_ff @(posedge clk) y <= add(a, {b[15] ^ sub, b[14:0]});
  logic [15:0] m; logic [4:0] z; always_comb begin m = i < 0 ? -i : i; z = clz(m); f = {i[15], z == 16 ? 5'd0 : 5'(30 - z), 10'((m << z) >> 5)}; end
endmodule
