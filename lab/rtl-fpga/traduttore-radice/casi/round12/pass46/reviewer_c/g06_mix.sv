// signs and widths as they are mixed in real datapaths
module g06 (input logic clk, input logic signed [7:0] a, b, input logic [7:0] u, input logic [3:0] n, input logic signed [3:0] sn, input logic [2:0] i, input logic signed [3:0][7:0] v, input logic [31:0] w, output logic signed [15:0] y0, y1, y2, y3, output logic [15:0] y4, y5, output logic signed [31:0] y6, y7, output logic c0, c1, c2, c3, output logic [7:0] z0, z1, z2);
  typedef struct packed { logic signed [7:0] re, im; } cpx_t; cpx_t x, k; logic signed [16:0] rr; assign x = w[15:0], k = w[31:16]; assign rr = x.re * k.re - x.im * k.im;
  always_ff @(posedge clk) begin
    y0 <= a * b + v[i[1:0]]; y1 <= a * u; y2 <= $signed(v[i[1:0]]) * a >>> n; y3 <= (a + b) >>> 1; y4 <= {a, u} >> n; y5 <= -a; y6 <= rr; y7 <= (a > 0 ? a : 0) + $signed({1'b0, u}) * sn;
    c0 <= a < u; c1 <= a < b; c2 <= $signed(u) < a; c3 <= v[0] < a; z0 <= (a + b + 8'sd1) / 2; z1 <= $signed(w[7:0]) % 5; z2 <= a[7] ? ~a + 1 : a;
  end
endmodule
