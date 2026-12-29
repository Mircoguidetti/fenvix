module flt(input logic [31:0] a, b, output logic [31:0] y, output logic nan, inf);
  typedef struct packed {logic s; logic [7:0] e; logic [22:0] m;} f_t; f_t x, z, r;
  logic [24:0] mx, mz; logic [8:0] ex; logic [25:0] sm; logic [4:0] lz; logic [7:0] sh;
  always_comb begin
    x = a; z = b; if ({b[30:0]} > {a[30:0]}) begin x = b; z = a; end
    nan = (&x.e && |x.m) || (&z.e && |z.m) || (&x.e && &z.e && x.s != z.s); inf = &x.e && !nan;
    mx = {1'b0, |x.e, x.m}; mz = {1'b0, |z.e, z.m}; sh = x.e - z.e; mz = sh > 24 ? '0 : mz >> sh;
    sm = x.s == z.s ? mx + mz : mx - mz; lz = 0;
    for (int i = 0; i < 24; i++) if (sm[i]) lz = 5'(23 - i);
    r.s = x.s;
    if (sm[24]) begin r.e = x.e + 1; r.m = sm[23:1]; end else if (x.e <= 8'(lz)) begin r.e = 0; r.m = '0; end else begin sm = sm << lz; r.e = x.e - 8'(lz); r.m = sm[22:0]; end
    y = nan ? 32'h7fc00000 : inf ? {x.s, 8'hff, 23'b0} : r;
  end
endmodule
