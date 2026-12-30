// noc credit + dynamic power: clock divider made of registers, mux of clocks without glitch, async set and reset
module t6 (input clk, arst, input sel, input [7:0] d, output logic [7:0] q, output logic co, output logic [3:0] cnt, output logic srq);
 logic d2, d4; always_ff @(posedge clk or posedge arst) if (arst) d2 <= 0; else d2 <= ~d2; always_ff @(posedge d2 or posedge arst) if (arst) d4 <= 0; else d4 <= ~d4;
 logic s1, s2; always_ff @(negedge d2 or posedge arst) if (arst) s1 <= 1; else s1 <= ~sel & ~s2; always_ff @(negedge d4 or posedge arst) if (arst) s2 <= 0; else s2 <= sel & ~s1; assign co = (d2 & s1) | (d4 & s2);
 always_ff @(posedge co or posedge arst) if (arst) cnt <= 0; else cnt <= cnt + 1; always_ff @(posedge clk) if (cnt[0]) q <= d; always @(posedge clk or posedge arst or negedge sel) if (arst) srq <= 0; else if (!sel) srq <= 1; else srq <= d[0];
endmodule
