module t02_afifo(input clk, input clkb, input we, input re, input [7:0] d, output reg [7:0] q, output full, empty);
reg [7:0] m [0:7]; reg [3:0] wp = 0, rp = 0, wg = 0, rg = 0, w1 = 0, w2 = 0, r1 = 0, r2 = 0; wire [3:0] wn = wp + (we & ~full), rn = rp + (re & ~empty);
always @(posedge clk) begin if (we & ~full) m[wp[2:0]] <= d; wp <= wn; wg <= wn ^ (wn >> 1); r1 <= rg; r2 <= r1; end
always @(posedge clkb) begin if (re & ~empty) q <= m[rp[2:0]]; rp <= rn; rg <= rn ^ (rn >> 1); w1 <= wg; w2 <= w1; end
assign empty = rg == w2; assign full = wg == {~r2[3:2], r2[1:0]}; endmodule
