// 256 lane activation: PWL segments table + interpolation, params in packed struct array loaded by CSR
package pw; typedef struct packed {logic signed [15:0] x0, y0; logic signed [15:0] k;} seg_t; endpackage
module d02 import pw::*; #(parameter int N = 256, S = 8) (input logic clk, rst_n, we, input logic [2:0] wa, input seg_t wd, input logic iv, input logic signed [N-1:0][15:0] x, output logic signed [N-1:0][15:0] y, output logic ov);
  seg_t [S-1:0] t; logic signed [15:0] xq [N]; seg_t sq [N]; logic v;
  function automatic seg_t pick(input logic signed [15:0] v, input seg_t [S-1:0] tb); pick = tb[0]; for (int i = 1; i < S; i++) if (v >= $signed(tb[i].x0)) pick = tb[i]; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t <= '0; v <= 0; ov <= 0; end else begin if (we) t[wa] <= wd; v <= iv; ov <= v;
    if (iv) for (int i = 0; i < N; i++) begin xq[i] <= x[i]; sq[i] <= pick(x[i], t); end
    if (v) for (int i = 0; i < N; i++) begin automatic logic signed [32:0] m = (xq[i] - sq[i].x0) * sq[i].k; automatic logic signed [32:0] r = (m >>> 12) + sq[i].y0; y[i] <= r > 32767 ? 16'sh7fff : r < -32768 ? 16'sh8000 : r[15:0]; end end
endmodule
