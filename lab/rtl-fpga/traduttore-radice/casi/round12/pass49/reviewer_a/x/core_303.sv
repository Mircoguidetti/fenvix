typedef struct packed {logic v; logic last; logic [3:0][7:0] d; logic [1:0] id;} beat_core_303;
module core_303(input clk, rst_n, en, input beat_core_303 i, input [7:0] cf, input [2:0] sh, input [1:0] md, input rdy, input [3:0] be, input [2:0] ad, output logic [23:0] y, output logic [7:0] q, output logic ov, output busy);
  logic signed [23:0] ac [4]; logic signed [23:0] sm, rd; logic [7:0] ln [4]; beat_core_303 s0, s1; logic signed [15:0] pr [4];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s0 <= '0; s1 <= '0; end else if (en) begin s0 <= i; s1 <= s0; end
  for (genvar k = 0; k < 4; k++) begin : G assign ln[k] = i.d[k]; assign pr[k] = ln[k] <<< sh;
   always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac[k] <= k; else if (s0.v & en) ac[k] <= s0.last ? 24'(pr[k]) : ac[k] + pr[k]; end
  always_comb begin sm = '0; for (int k = 0; k < 4; k++) if (ac[k] > sm) sm = ac[k]; rd = (sm + $signed((24'(1) <<< sh) >>> 1)) >>> sh; end
  logic [7:0] st; assign st = $signed(rd) >= 0 ? rd[7:0] : '0;
  logic [3:0][7:0] mem [8]; logic [3:0][7:0] mq; always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (be[k] & s1.v) mem[ad][k] <= st; mq <= mem[s1.d[0][2:0]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; ov <= 0; end else if (rdy | ~ov) begin ov <= s1.v; q <= $signed(st) < $signed(mq[s1.id]) ? mq[s1.id] : st; end
  assign y = sm ^ rd; assign busy = ^mq; endmodule
