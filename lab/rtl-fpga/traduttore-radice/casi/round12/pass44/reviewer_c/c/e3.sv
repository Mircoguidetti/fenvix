// reciprocal / inverse sqrt with localparam tables built by constant functions, Newton step, block floating point quantiser with stochastic rounding
package tab;
  typedef logic [9:0] rom_t [32];
  function automatic rom_t mk(); rom_t r; for (int i = 0; i < 32; i++) r[i] = 10'((1 << 15) / (32 + i) - 1 + (i == 0 ? 0 : 1)); return r; endfunction
  function automatic logic [15:0][8:0] sq(); logic [15:0][8:0] o; for (int i = 0; i < 16; i++) begin int s; s = 0; for (int k = 256; k > 0; k = k >> 1) if ((s + k) * (s + k) * (16 + i) <= 1048576) s += k; o[i] = 9'(s); end return o; endfunction
  localparam rom_t RCP = mk(); localparam logic [15:0][8:0] ISQ = sq();
endpackage
module e3 import tab::*; #(parameter int N = 4) (input logic clk, rst_n, input logic [15:0] x, input logic signed [15:0] v [N], input logic en, output logic [15:0] rc, output logic [9:0] is, output logic [4:0] ex, output logic signed [7:0] m [N], output logic zero, input logic sto);
  logic [15:0] nx; logic [3:0] lz; logic [9:0] r0; logic [25:0] p1; logic [31:0] p2; logic [15:0] n1; logic [9:0] r1; logic [3:0] l1; logic [15:0] lf;
  function automatic logic [3:0] clz(logic [15:0] a); for (int i = 15; i >= 0; i--) if (a[i]) return 4'(15 - i); return 4'd15; endfunction
  always_comb begin lz = clz(x); nx = x << lz; r0 = RCP[nx[14:10]]; end
  always_ff @(posedge clk) begin n1 <= nx; r1 <= r0; l1 <= lz; zero <= x == '0; is <= 10'(ISQ[nx[14:11]]) + (lz[0] ? 10'd0 : 10'(ISQ[nx[14:11]] >> 2)); end
  assign p1 = r1 * n1; assign p2 = r1 * (26'h2000000 - p1);
  always_ff @(posedge clk) rc <= zero ? '1 : 16'(p2[31:16] >> (4'd15 - l1));
  logic [15:0] mg [N]; logic [15:0] orr; logic [3:0] sh; logic signed [15:0] vq [N];
  always_comb begin orr = '0; foreach (v[i]) begin mg[i] = v[i][15] ? ~v[i] : v[i]; orr |= mg[i]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sh <= '0; ex <= '0; lf <= 16'h1; end else begin lf <= {lf[14:0], ^(lf & 16'hB400)}; if (en) begin sh <= clz(orr) >= 4'd9 ? 4'd0 : 4'd9 - clz(orr); ex <= 5'(clz(orr)) + 5'd3; end end
  always_ff @(posedge clk) if (en) vq <= v;
  for (genvar i = 0; i < N; i++) begin : q logic signed [16:0] t; logic [15:0] rnd; assign rnd = sto ? ({lf[i +: 8], 8'h0} >> (5'd16 - 5'(sh))) : (sh == 0 ? '0 : 16'd1 << (sh - 1));
    assign t = ($signed({vq[i][15], vq[i]}) + $signed({1'b0, rnd})) >>> sh; always_ff @(posedge clk) m[i] <= t > 17'sd127 ? 8'sd127 : t < -17'sd127 ? -8'sd127 : 8'(t); end
endmodule
