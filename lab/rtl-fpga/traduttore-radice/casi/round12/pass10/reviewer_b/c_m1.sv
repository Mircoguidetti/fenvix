// two-clock SDRAM-like + dual port ram with different widths, clock gating cell instance, reset sync tree
module icg(input clk, en, te, output gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module m1(input ca, cb, input rst_n, input [7:0] d, input we, input [4:0] wa, input [2:0] ra, input re, te, output logic [31:0] q, output logic [7:0] ev, output logic pulse);
 logic [31:0] m [8]; wire ga, gb; icg i0(ca, we, te, ga); icg i1(.clk(cb), .en(re), .te, .gclk(gb)); always_ff @(posedge ga) m[wa[4:2]][8*wa[1:0] +: 8] <= d; always_ff @(posedge gb) q <= m[ra];
 logic tg; logic [2:0] s; always_ff @(posedge ca or negedge rst_n) if (!rst_n) tg<=0; else if (we && wa==5'd3) tg<=~tg; always_ff @(posedge cb or negedge rst_n) if (!rst_n) s<=0; else s<={s[1:0],tg}; assign pulse = s[2]^s[1]; always_ff @(posedge cb or negedge rst_n) if (!rst_n) ev<=0; else if (pulse) ev<=ev+1; endmodule
