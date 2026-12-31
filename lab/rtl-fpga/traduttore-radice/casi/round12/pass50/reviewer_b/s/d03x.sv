
// float16 multiply-add: normalise, round to nearest even
module fma(input logic clk, input logic [15:0] a, b, c, output logic [15:0] y, output logic nan);
  typedef struct packed { logic s; logic [4:0] e; logic [9:0] m; } fp_t; fp_t x, z, w; assign x = a, z = b, w = c;
  logic [21:0] pm; logic signed [7:0] pe; logic ps; logic [35:0] p1, c1, sm; logic signed [7:0] d; logic sticky; logic [5:0] lz; logic signed [7:0] e; logic rs; logic [35:0] nm; logic [11:0] rr; logic up;
  function automatic logic [5:0] clz(input logic [35:0] v); clz = 6'd36; for (int i = 0; i < 36; i++) if (v[i]) clz = 6'(35 - i); endfunction
  always_comb begin ps = x.s ^ z.s; pm = {|x.e, x.m} * {|z.e, z.m}; pe = $signed({3'b0, x.e}) + $signed({3'b0, z.e}) - 8'sd15; d = pe - $signed({3'b0, w.e}); p1 = {2'b0, pm, 12'b0}; c1 = {3'b0, |w.e, w.m, 22'b0}; sticky = 0;
    if (d >= 0) begin if (d > 35) begin sticky = |c1; c1 = 0; end else begin for (int i = 0; i < 36; i++) if (i < d) sticky |= c1[i]; c1 >>= d[5:0]; end e = pe; end
    else begin if (-d > 35) begin sticky = |p1; p1 = 0; end else begin for (int i = 0; i < 36; i++) if (i < -d) sticky |= p1[i]; p1 >>= -d; end e = {3'b0, w.e}; end
    if (ps == w.s) begin sm = p1 + c1; rs = ps; end else if (p1 >= c1) begin sm = p1 - c1 - sticky; rs = ps; end else begin sm = c1 - p1 - sticky; rs = w.s; end
    lz = clz(sm); nm = sm << lz; e = e + 8'sd3 - $signed({2'b0, lz}); up = nm[24] & (nm[25] | (|nm[23:0]) | sticky); rr = {1'b0, nm[35:25]} + up; if (rr[11]) begin rr >>= 1; e = e + 1; end end
  always_ff @(posedge clk) begin nan <= &x.e | &z.e | &w.e; if (sm == 0 || e <= 0) y <= {rs, 15'b0}; else if (e >= 31) y <= {rs, 5'h1f, 10'b0}; else y <= {rs, e[4:0], rr[9:0]}; end

endmodule
module d03x(input logic clk, input logic [SIZE-1:0][15:0] a, b, c, output logic [SIZE-1:0][15:0] y, output logic [SIZE-1:0] n); for (genvar i = 0; i < SIZE; i++) fma u(clk, a[i], b[i], c[i], y[i], n[i]); endmodule
