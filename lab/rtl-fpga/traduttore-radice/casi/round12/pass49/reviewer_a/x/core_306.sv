typedef struct packed {logic v; logic last; logic signed [3:0][11:0] d; logic [1:0] id;} beat_core_306;
module core_306(input clk, rst_n, en, input beat_core_306 i, input [11:0] cf, input [2:0] sh, input [1:0] md, input rdy, input [3:0] be, input [2:0] ad, output logic [23:0] y, output logic [11:0] q, output logic ov, output busy);
  logic signed [23:0] ac [4]; logic signed [23:0] sm, rd; logic signed [11:0] ln [4]; beat_core_306 s0, s1; logic signed [23:0] pr [4];
  always_ff @(posedge clk) if (!rst_n) begin s0 <= '0; s1 <= '0; end else if (1) begin s0 <= i; s1 <= s0; end
  for (genvar k = 0; k < 4; k++) begin : G assign ln[k] = s0.d[3 - k]; assign pr[k] = $signed(s0.d[k]) * $signed({1'b0, cf[11:1]});
   always_ff @(posedge clk) if (!rst_n) ac[k] <= -1; else if (s0.v & en) ac[k] <= ac[k] + (md[0] ? pr[k] : -pr[k]); end
  always_comb begin sm = '0; for (int k = 0; k < 4; k++) if (be[k]) sm = sm + ac[k]; rd = (sm + $signed({23'd0, |sh} << (sh - 3'd1))) >>> sh; end
  logic [11:0] st; assign st = rd > 24'sd2047 ? 12'h7ff : rd < -24'sd2048 ? 12'h800 : rd[11:0];
  logic [3:0][11:0] mem [8]; logic [3:0][11:0] mq; always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (be[k] & s1.v) mem[ad][k] <= st; mq <= mem[s1.d[0][2:0]]; end
  always_ff @(posedge clk) if (!rst_n) begin q <= '0; ov <= 0; end else if (rdy | ~ov) begin ov <= s1.v; q <= $signed(st) < $signed(mq[s1.id]) ? mq[s1.id] : st; end
  assign y = rd; assign busy = ov & ~rdy; endmodule
