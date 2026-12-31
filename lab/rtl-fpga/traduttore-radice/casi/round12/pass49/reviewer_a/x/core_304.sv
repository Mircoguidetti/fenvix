typedef struct packed {logic v; logic last; logic signed [1:0][15:0] d; logic [0:0] id;} beat_core_304;
module core_304(input clk, rst_n, en, input beat_core_304 i, input [15:0] cf, input [2:0] sh, input [1:0] md, input rdy, input [1:0] be, input [2:0] ad, output logic [39:0] y, output logic [15:0] q, output logic ov, output busy);
  logic signed [39:0] ac [2]; logic signed [39:0] sm, rd; logic signed [15:0] ln [2]; beat_core_304 s0, s1; logic signed [31:0] pr [2];
  always_ff @(posedge clk) if (!rst_n) begin s0 <= '0; s1 <= '0; end else if (1) begin s0 <= i; s1 <= s0; end
  for (genvar k = 0; k < 2; k++) begin : G assign ln[k] = s0.d[k]; assign pr[k] = $signed(ln[k]) * $signed(cf);
   always_ff @(posedge clk) if (!rst_n) ac[k] <= k; else if (s0.v & en) ac[k] <= s0.last ? 40'(pr[k]) : ac[k] + pr[k]; end
  always_comb begin sm = '0; for (int k = 0; k < 2; k++) if (ac[k] > sm) sm = ac[k]; rd = (sm + $signed(40'sd1 <<< (sh - 1))) >>> sh; end
  logic [15:0] st; assign st = rd > 40'sd32767 ? 16'h7fff : rd < -40'sd32768 ? 16'h8000 : rd[15:0];
  logic [1:0][15:0] mem [8]; logic [1:0][15:0] mq; always_ff @(posedge clk) begin for (int k = 0; k < 2; k++) if (be[k] & s1.v) mem[ad][k] <= st ^ s1.d[k]; mq <= mem[ad]; end
  always_ff @(posedge clk) if (!rst_n) begin q <= '0; ov <= 0; end else if (rdy | ~ov) begin ov <= s1.v; unique case (md) 0: q <= st; 1: q <= mq[s1.id]; 2: q <= st > mq[0] ? st : mq[0]; default: q <= s1.d[s1.id]; endcase end
  assign y = rd; assign busy = |{s0.v, s1.v, ov}; endmodule
