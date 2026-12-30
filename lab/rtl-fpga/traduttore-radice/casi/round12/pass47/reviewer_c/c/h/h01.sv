package fp16; typedef struct packed {logic s; logic [4:0] e; logic [9:0] m;} fp_t;
  localparam fp_t QNAN = '{s:0, e:5'h1f, m:10'h200};
  function automatic logic is_nan(fp_t a); return a.e == '1 && a.m != 0; endfunction
  function automatic logic is_inf(fp_t a); return &a.e && a.m == 0; endfunction
  function automatic logic [3:0] lzc14(input logic [13:0] x);
    lzc14 = 4'd14; for (int i = 13; i >= 0; i--) if (x[i]) begin lzc14 = 4'(13 - i); break; end
  endfunction
  function automatic fp_t add(input fp_t a, b);
    fp_t x, y, r; logic [13:0] mx, my, ms; logic [14:0] sum; logic [4:0] d; logic st; logic [5:0] e; logic [3:0] lz; logic up;
    if (is_nan(a) || is_nan(b) || (is_inf(a) && is_inf(b) && a.s != b.s)) return QNAN;
    if (is_inf(a)) return a; if (is_inf(b)) return b;
    if ({a.e, a.m} >= {b.e, b.m}) begin x = a; y = b; end else begin x = b; y = a; end
    mx = {x.e != 0, x.m, 3'b0}; my = {y.e != 0, y.m, 3'b0};
    d = (x.e == 0 ? 5'd1 : x.e) - (y.e == 0 ? 5'd1 : y.e);
    ms = d > 13 ? {13'b0, |my} : (my >> d) | 14'(|(my & ~('1 << d)));
    sum = x.s == y.s ? mx + ms : mx - ms;
    e = {1'b0, x.e == 0 ? 5'd1 : x.e};
    if (sum[14]) begin sum = {1'b0, sum[14:2], sum[1] | sum[0]}; e++; end
    else begin lz = lzc14(sum[13:0]); if (6'(lz) >= e) lz = 4'(e - 6'd1); sum <<= lz; e -= 6'(lz); end
    up = sum[2] && (sum[1:0] != 0 || sum[3]);
    if (!sum[13]) e = 0;
    r = {x.s && (sum != 0 || y.s), 15'({e[4:0], sum[12:3]} + 15'(up))};
    if (e >= 31 || r.e == '1) r = '{s: x.s, e: '1, m: '0};
    return r;
  endfunction
endpackage
module h01 import fp16::*; #(parameter int N = 64) (input logic clk, iv, input fp_t [N-1:0] x, output fp_t y, output logic ov);
  function automatic fp_t tree(input fp_t [N-1:0] v); fp_t t [2*N]; for (int i = 0; i < N; i++) t[N+i] = v[i]; for (int i = N-1; i > 0; i--) t[i] = add(t[2*i], t[2*i+1]); return t[1]; endfunction
  always_ff @(posedge clk) begin ov <= iv; if (iv) y <= tree(x); end
endmodule
