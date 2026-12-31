typedef struct packed {logic v; logic last; logic signed [3:0][15:0] d; logic [1:0] id;} beat_core_310;
module core_310(input clk, rst_n, en, input beat_core_310 i, input [15:0] cf, input [2:0] sh, input [1:0] md, input rdy, input [3:0] be, input [2:0] ad, output logic [39:0] y, output logic [15:0] q, output logic ov, output busy);
  logic signed [39:0] ac [4]; logic signed [39:0] sm, rd; logic signed [15:0] ln [4]; beat_core_310 s0, s1; logic signed [31:0] pr [4];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s0 <= '0; s1 <= '0; end else if (rdy | ~s1.v) begin s0 <= i; s1 <= s0; end
  for (genvar k = 0; k < 4; k++) begin : G assign ln[k] = s0.d[3 - k]; assign pr[k] = ln[k] * cf;
   always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac[k] <= k; else if (s0.v & en) ac[k] <= ac[(k + 1) % 4] - pr[k]; end
  always_comb begin sm = '0; for (int k = 0; k < 4; k++) sm = k == 0 ? ac[0] : (sm ^ ac[k]) - (k & 1); rd = (sm + $signed(40'sd1 <<< (sh - 1))) >>> sh; end
  logic [15:0] st; assign st = (|rd[39:15] & ~&rd[39:15]) ? {rd[39], {15{~rd[39]}}} : rd[15:0];
  logic [3:0][15:0] mem [8]; logic [3:0][15:0] mq; always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (be[k] & s1.v) mem[ad][k] <= s1.d[k]; mq <= mem[s1.d[0][2:0]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; ov <= 0; end else if (rdy | ~ov) begin ov <= s1.v; q <= $signed(st) < $signed(mq[s1.id]) ? mq[s1.id] : st; end
  assign y = sm; assign busy = ov & ~rdy; endmodule
