// bf16 <-> fp32 <-> int8, bf16 adder with 3 extra bits, dot of 8 with max exponent alignment
package bf; typedef struct packed { logic s; logic [7:0] e; logic [6:0] m; } b16_t; typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } f32_t;
  function automatic b16_t to_b(f32_t x); logic [15:0] t; logic up; up = x.m[15] & (|x.m[14:0] | x.m[16]); t = {x.s, x.e, x.m[22:16]} + 16'(up); if (&x.e && |x.m) t = {x.s, 8'hff, 7'h40}; return b16_t'(t); endfunction
  function automatic logic signed [7:0] to_i8(b16_t x, logic signed [7:0] sc); logic signed [9:0] sh; logic [15:0] v; logic [8:0] r; sh = 10'(x.e) + 10'(sc) - 10'sd127; v = {8'b0, 1'b1, x.m} ;
    if (x.e == 0 || sh < -1) return '0; if (sh > 6) return x.s ? -8'sd128 : 8'sd127; v = sh < 0 ? v >> 1 : v << sh; r = {1'b0, v[14:7]} + 9'(v[6]); if (r > 127) return x.s ? 8'h80 : 8'h7f; return x.s ? -r[7:0] : r[7:0]; endfunction
  function automatic b16_t add(b16_t a, b); logic [7:0] ex; b16_t x, y; logic [11:0] mx, my; logic [12:0] s; logic [7:0] d; logic [3:0] lz; logic st;
    if (a[14:0] >= b[14:0]) begin x = a; y = b; end else begin x = b; y = a; end
    d = x.e - y.e; mx = {x.e != 0, x.m, 4'b0}; my = {y.e != 0, y.m, 4'b0}; st = 0; for (int i = 0; i < 12; i++) if (i < d) st |= my[i]; my = my >> d; my[0] |= st;
    s = x.s ^ y.s ? mx - my : mx + my; ex = x.e; if (s[12]) begin s = {1'b0, s[12:2], s[1] | s[0]}; ex++; end
    lz = 12; for (int i = 0; i < 12; i++) if (s[i]) lz = 4'(11 - i);
    if (lz >= ex) return '{x.s, 0, 0}; s <<= lz; ex -= 8'(lz); if (s[3] && (|s[2:0] || s[4])) begin s = s + 13'd16; if (s[12]) ex++; end
    return &x.e ? x : '{x.s, ex, s[10:4]}; endfunction
endpackage
module f02 import bf::*; (input logic clk, v, input b16_t [7:0] a, b, input f32_t f, input logic signed [7:0] sc, output b16_t r, output logic signed [7:0] i8, output b16_t ad, output logic [7:0] mxe, output logic signed [31:0] fx);
  logic [8:0] e [8]; logic [15:0] m [8]; logic s [8]; logic signed [31:0] sum; logic [8:0] mx;
  always_comb begin mx = 0; for (int i = 0; i < 8; i++) begin e[i] = a[i].e == 0 || b[i].e == 0 ? 0 : a[i].e + b[i].e; m[i] = {1'b1, a[i].m} * {1'b1, b[i].m}; s[i] = a[i].s ^ b[i].s; if (e[i] > mx) mx = e[i]; end
    sum = 0; for (int i = 0; i < 8; i++) begin automatic logic [8:0] d = mx - e[i]; automatic logic [26:0] t = e[i] == 0 || d > 26 ? 0 : {m[i], 11'b0} >> d; sum += s[i] ? -$signed({5'b0, t}) : $signed({5'b0, t}); end end
  always_ff @(posedge clk) if (v) begin r <= to_b(f); i8 <= to_i8(a[0], sc); ad <= add(a[1], b[1]); mxe <= mx[8] ? 8'hff : mx[7:0]; fx <= sum; end
endmodule
