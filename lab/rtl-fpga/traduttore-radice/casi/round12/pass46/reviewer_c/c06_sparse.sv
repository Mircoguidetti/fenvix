// sparse unit: bit mask -> packed non-zero values, and back (expander), 32 lanes, with a queue that takes a variable number of elements
package sp; parameter int N = 32; typedef logic [7:0] b_t; typedef struct packed { b_t v; logic [4:0] idx; } nz_t; endpackage
module c06 import sp::*; (input logic clk, rst_n, iv, output logic ir, input b_t [N-1:0] d, input logic flush, output logic ov, input logic ordy, output nz_t [7:0] o, output logic [7:0] ok, output logic [6:0] level, input logic [N-1:0] em, output b_t [N-1:0] ex);
  logic [N-1:0] nz; logic [5:0] pre [N+1]; nz_t [N-1:0] c; nz_t buf_q [64], buf_d [64]; logic [6:0] cnt; logic [5:0] wp, rp; logic [3:0] take;
  always_comb begin
    pre[0] = '0; c = '0;
    for (int i = 0; i < N; i++) begin nz[i] = |d[i]; pre[i+1] = pre[i] + 6'(nz[i]); if (nz[i]) c[pre[i][4:0]] = '{v: d[i], idx: 5'(i)}; end
  end
  assign ir = cnt <= 7'd32, level = cnt;
  assign take = cnt >= 8 ? 4'd8 : flush ? cnt[3:0] : 4'd0;
  assign ov = take != 0;
  always_comb begin buf_d = buf_q; if (iv && ir) for (int i = 0; i < N; i++) if (6'(i) < pre[N]) buf_d[6'(wp + i)] = c[i]; end
  always_ff @(posedge clk) buf_q <= buf_d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt <= '0; wp <= '0; rp <= '0; end
    else begin
      if (iv && ir) wp <= wp + pre[N];
      if (ov && ordy) rp <= rp + 6'(take);
      cnt <= cnt + (iv && ir ? 7'(pre[N]) : 7'd0) - (ov && ordy ? 7'(take) : 7'd0);
    end
  for (genvar i = 0; i < 8; i++) begin : g assign o[i] = buf_q[6'(rp + i)]; assign ok[i] = 4'(i) < take; end
  always_comb begin automatic logic [4:0] k = 0; for (int i = 0; i < N; i++) begin ex[i] = em[i] ? o[k[2:0]].v : 8'd0; if (em[i]) k++; end end
endmodule
