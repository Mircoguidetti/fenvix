// packed struct with signed members through ports of instances, arrays of instances with slices, port widths that differ on purpose
package vp; typedef struct packed {logic signed [11:0] re, im;} cx_t; typedef struct packed {logic v; cx_t [3:0] d;} bus_t; 
 function automatic cx_t cmul(input cx_t a, b); logic signed [24:0] r, i; r = a.re * b.re - a.im * b.im; i = a.re * b.im + a.im * b.re; return '{re: 12'((r + 25'sd1024) >>> 11), im: 12'((i + 25'sd1024) >>> 11)}; endfunction
 function automatic cx_t cadd(input cx_t a, b, input logic s); cx_t r; r.re = 12'((13'(a.re) + (s ? -13'(b.re) : 13'(b.re))) >>> 1); r.im = 12'((13'(a.im) + (s ? -13'(b.im) : 13'(b.im))) >>> 1); return r; endfunction endpackage
module bf import vp::*; (input logic clk, input cx_t a, b, w, output cx_t x, y); cx_t t; assign t = cmul(b, w); always_ff @(posedge clk) begin x <= cadd(a, t, 0); y <= cadd(a, t, 1); end endmodule
module v01 import vp::*; #(parameter int N = 16, LG = 4) (input logic clk, rst_n, input logic iv, input cx_t [N-1:0] i, output logic ov, output cx_t [N-1:0] o);
  cx_t s [LG+1][N]; logic [LG-1:0] vp_; 
  localparam cx_t TW [8] = '{'{12'sd2047, 12'sd0}, '{12'sd1891, -12'sd783}, '{12'sd1447, -12'sd1447}, '{12'sd783, -12'sd1891}, '{12'sd0, -12'sd2048}, '{-12'sd783, -12'sd1891}, '{-12'sd1447, -12'sd1447}, '{-12'sd1891, -12'sd783}};
  function automatic int rev(input int k); int r = 0; for (int b = 0; b < LG; b++) r |= ((k >> b) & 1) << (LG - 1 - b); return r; endfunction
  for (genvar k = 0; k < N; k++) begin assign s[0][k] = i[rev(k)]; assign o[k] = s[LG][k]; end
  for (genvar g = 0; g < LG; g++) begin : st localparam int H = 1 << g; for (genvar k = 0; k < N; k++) if ((k & H) == 0) begin : b bf u (.clk, .a(s[g][k]), .b(s[g][k+H]), .w(TW[(k % H) * (N/2/H)]), .x(s[g+1][k]), .y(s[g+1][k+H])); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vp_ <= '0; else vp_ <= {vp_[LG-2:0], iv}; assign ov = vp_[LG-1];
endmodule
