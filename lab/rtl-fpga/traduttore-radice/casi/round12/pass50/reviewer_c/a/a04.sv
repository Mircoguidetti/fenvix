// radix-4 FFT stage, 16 points of complex numbers, structs with sign in arrays, twiddles from a constant function, convergent rounding
package cx_pkg;
  typedef struct packed { logic signed [15:0] re, im; } cpx_t;
  typedef struct packed { logic signed [17:0] re, im; } cpw_t;
  localparam logic signed [15:0] COS [16] = '{16'sd32767, 16'sd30273, 16'sd23170, 16'sd12539, 0, -16'sd12539, -16'sd23170, -16'sd30273, -16'sd32768, -16'sd30273, -16'sd23170, -16'sd12539, 0, 16'sd12539, 16'sd23170, 16'sd30273};
  function automatic cpx_t tw(input int k); return '{re: COS[k & 15], im: COS[(k + 4) & 15]}; endfunction
  function automatic logic signed [15:0] rnd(input logic signed [35:0] v);
    logic signed [35:0] r; r = (v + 36'sd32768 + {35'b0, v[17]} * 0) >>> 17; if (v[16:0] == 17'h10000) r[0] = 0;
    if (r > 32767) return 32767; else if (r < -32768) return -16'sd32768; return r[15:0];
  endfunction
  function automatic cpx_t cmul(input cpw_t a, input cpx_t b);
    logic signed [35:0] x, y; x = a.re * b.re - a.im * b.im; y = a.re * b.im + a.im * b.re; return {rnd(x), rnd(y)};
  endfunction
endpackage
module a04 import cx_pkg::*; (input logic clk, rst_n, input logic iv, inv, input cpx_t [15:0] x, output cpx_t y [16], output logic ov);
  cpw_t s1 [16]; cpx_t t1 [4][4]; logic [3:0] vp; logic ip [3];
  function automatic void bf4(input cpx_t a, b, c, d, input logic i, output cpw_t w [4]);
    cpw_t p, q, r, s, jt;
    p.re = a.re + c.re; p.im = a.im + c.im; q.re = a.re - c.re; q.im = a.im - c.im;
    r.re = b.re + d.re; r.im = b.im + d.im; s.re = b.re - d.re; s.im = b.im - d.im;
    jt = i ? cpw_t'{re: -s.im, im: s.re} : cpw_t'{re: s.im, im: -s.re};
    w[0].re = p.re + r.re; w[0].im = p.im + r.im; w[2].re = p.re - r.re; w[2].im = p.im - r.im;
    w[1].re = q.re + jt.re; w[1].im = q.im + jt.im; w[3].re = q.re - jt.re; w[3].im = q.im - jt.im;
  endfunction
  cpw_t bo [4][4], bo2 [4][4];
  always_comb for (int i = 0; i < 4; i++) bf4(x[i], x[i + 4], x[i + 8], x[i + 12], inv, bo[i]);
  always_ff @(posedge clk) begin
    for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) t1[j][i] <= cmul(bo[i][j], tw(inv ? 16 - i * j : i * j));
    ip[0] <= inv; ip[1] <= ip[0];
  end
  always_comb for (int i = 0; i < 4; i++) bf4(t1[i][0], t1[i][1], t1[i][2], t1[i][3], ip[0], bo2[i]);
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) begin y[i + 4 * j].re <= rnd({{2{bo2[i][j].re[17]}}, bo2[i][j].re, 16'b0} >>> 0); y[i + 4 * j].im <= 16'(bo2[i][j].im >>> 2); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vp <= '0; else vp <= {vp[2:0], iv};
  assign ov = vp[1];
endmodule
