typedef struct packed {logic v; logic last; logic signed [1:0][11:0] d; logic [0:0] id;} beat_core_312;
module core_312(input clk, rst_n, en, input beat_core_312 i, input [11:0] cf, input [2:0] sh, input [1:0] md, input rdy, input [1:0] be, input [2:0] ad, output logic [19:0] y, output logic [11:0] q, output logic ov, output busy);
  logic signed [19:0] ac [2]; logic signed [19:0] sm, rd; logic signed [11:0] ln [2]; beat_core_312 s0, s1; logic signed [23:0] pr [2];
  always_ff @(posedge clk) if (!rst_n) begin s0 <= '0; s1 <= '0; end else if (rdy | ~s1.v) begin s0 <= i; s1 <= s0; end
  for (genvar k = 0; k < 2; k++) begin : G assign ln[k] = s0.d[k]; assign pr[k] = $signed(ln[k]) * $signed(cf);
   always_ff @(posedge clk) if (!rst_n) ac[k] <= -1; else if (s0.v & en) ac[k] <= ac[k] + (md[0] ? pr[k] : -pr[k]); end
  always_comb begin sm = '0; for (int k = 0; k < 2; k++) sm += ac[k]; rd = (sm + $signed((20'(1) <<< sh) >>> 1)) >>> sh; end
  logic [11:0] st; assign st = (|rd[19:11] & ~&rd[19:11]) ? {rd[19], {11{~rd[19]}}} : rd[11:0];
  logic [1:0][11:0] mem [8]; logic [1:0][11:0] mq; always_ff @(posedge clk) begin for (int k = 0; k < 2; k++) if (be[k] & s1.v) mem[ad][k] <= st ^ s1.d[k]; mq <= mem[ad ^ 3'd1]; end
  always_ff @(posedge clk) if (!rst_n) begin q <= '0; ov <= 0; end else if (rdy | ~ov) begin ov <= s1.v; case (md) 0: q <= st; 1, 2: q <= mq[s1.id] + st; default: ; endcase end
  assign y = ac[i.id]; assign busy = |{s0.v, s1.v, ov}; endmodule
