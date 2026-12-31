// pipelined FP32 fused multiply add with stall, pipeline register structs per stage in an array, generate stages by functions with struct arguments, flags as enum masks
package fm; typedef struct packed { logic v; logic s, es; logic [9:0] e; logic [75:0] m; logic [2:0] rm; logic nan, inf, z; logic [4:0] tag; } st_t;
  typedef struct packed { logic s; logic [7:0] e; logic [22:0] f; } f_t; function automatic logic isn(f_t x); return &x.e & |x.f; endfunction function automatic logic isi(f_t x); return &x.e & ~|x.f; endfunction function automatic logic isz(f_t x); return ~|x.e; endfunction
  function automatic st_t mulal(input f_t a, b, c, input logic [2:0] rm, input logic [4:0] tag); st_t r; logic [47:0] p; logic signed [10:0] ep, d; logic [75:0] x, y; logic ps, sw, stk; r = '0; r.v = 1; r.rm = rm; r.tag = tag;
    p = {1'b1, a.f} * {1'b1, b.f}; if (isz(a) | isz(b)) p = 0; ep = 11'(a.e) + 11'(b.e) - 11'sd127; ps = a.s ^ b.s; x = {1'b0, p, 27'b0}; y = isz(c) ? '0 : {2'b0, 1'b1, c.f, 50'b0}; d = ep - 11'(c.e);
    r.nan = isn(a) | isn(b) | isn(c) | (isi(a) & isz(b)) | (isz(a) & isi(b)) | ((isi(a) | isi(b)) & isi(c) & (ps != c.s)); r.inf = isi(a) | isi(b) | isi(c); if (r.inf) begin r.s = isi(c) ? c.s : ps; return r; end
    stk = 0; if (p == 0) begin x = y; y = 0; r.e = 10'(c.e); r.s = c.s; r.es = 0; end else if (d >= 0) begin stk = d > 75 ? |y : |(y & ((76'd1 << d[6:0]) - 76'd1)); y = d > 75 ? '0 : y >> d[6:0]; r.e = ep[9:0]; r.s = ps; r.es = ps ^ c.s; end else begin logic [75:0] t; stk = -d > 75 ? |x : |(x & ((76'd1 << 7'(-d)) - 76'd1)); t = -d > 75 ? '0 : x >> 7'(-d); x = y; y = t; r.e = 10'(c.e); r.s = c.s; r.es = ps ^ c.s; end
    if (r.es) begin logic [76:0] q; q = {1'b0, x} - {1'b0, y} - 77'(stk); if (q[76]) begin q = -q; r.s = ~r.s; end r.m = q[75:0] | 76'(stk); end else r.m = (x + y) | 76'(stk); if (r.m == 0 && r.es) r.s = rm == 2; return r; endfunction
  function automatic st_t norm(input st_t i); st_t r; logic [6:0] z; r = i; z = 0; for (int k = 6; k >= 0; k--) if ((r.m >> (76 - (1 << k))) == 0 && z + (1 << k) < 76) begin r.m = r.m << (1 << k); z[k] = 1; end r.e = i.e + 10'd2 - 10'(z); r.z = r.m == 0; return r; endfunction
  function automatic logic [31:0] rnd(input st_t i); logic g, s, u; logic [24:0] m; logic [9:0] e; {g, s} = {i.m[51], |i.m[50:0]}; unique case (i.rm) 0: u = g & (s | i.m[52]); 1: u = 0; 2: u = i.s & (g | s); 3: u = ~i.s & (g | s); default: u = g; endcase m = {1'b0, i.m[75:52]} + 25'(u); e = i.e + 10'(m[24]);
    if (i.nan) return 32'h7fc0_0000; if (i.inf) return {i.s, 8'hff, 23'b0}; if (i.z || $signed(e) <= 0) return {i.s, 31'b0}; if ($signed(e) >= 255) return {i.s, 8'hff, 23'b0}; return {i.s, e[7:0], m[24] ? 23'b0 : m[22:0]}; endfunction
endpackage
module f02 import fm::*; (input logic clk, rst_n, input logic v, output logic r, input f_t a, b, c, input logic [2:0] rm, input logic [4:0] tag, output logic ov, input logic ordy, output logic [31:0] y, output logic [4:0] otag);
  st_t p [3]; logic [31:0] yq; logic yv; logic [4:0] yt; logic [3:0] adv; assign adv[3] = !yv || ordy; assign adv[2] = !p[2].v || adv[3]; assign adv[1] = !p[1].v || adv[2]; assign adv[0] = !p[0].v || adv[1]; assign r = adv[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (p[i]) p[i] <= '0; yv <= 0; yq <= 0; yt <= 0; end else begin
    if (adv[0]) begin p[0] <= mulal(a, b, c, rm, tag); p[0].v <= v; end if (adv[1]) p[1] <= p[0]; if (adv[2]) p[2] <= norm(p[1]); if (adv[3]) begin yq <= rnd(p[2]); yv <= p[2].v; yt <= p[2].tag; end end
  assign ov = yv, y = yq, otag = yt;
endmodule
