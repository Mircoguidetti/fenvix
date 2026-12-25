module t(input wclk, rclk, input wr, rd, input [7:0] d, output [7:0] q, output full, empty); reg [7:0] m [0:7]; reg [3:0] wp=0, rp=0, wg=0, rg=0, wg1=0, wg2=0, rg1=0, rg2=0;
 wire [3:0] wn = wp + (wr & ~full), rn = rp + (rd & ~empty); always @(posedge wclk) begin if (wr & ~full) m[wp[2:0]] <= d; wp <= wn; wg <= wn ^ (wn >> 1); {rg2, rg1} <= {rg1, rg}; end
 always @(posedge rclk) begin rp <= rn; rg <= rn ^ (rn >> 1); {wg2, wg1} <= {wg1, wg}; end assign empty = rg == wg2; assign full = wg == {~rg2[3:2], rg2[1:0]}; assign q = m[rp[2:0]]; endmodule
