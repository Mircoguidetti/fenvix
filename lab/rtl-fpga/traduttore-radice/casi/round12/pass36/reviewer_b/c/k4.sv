module k4(input wclk, rclk, input wrst_n, rrst_n, input w, r, input [7:0] d, output full, empty, output [7:0] q);
 logic [7:0] m[8]; logic [3:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; wire [3:0] wn = wb + (w&~full), rn = rb + (r&~empty);
 always_ff @(posedge wclk) if (w&~full) m[wb[2:0]] <= d;
 always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb,wg,rg1,rg2} <= '0; else begin wb<=wn; wg<=(wn>>1)^wn; rg1<=rg; rg2<=rg1; end
 always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) {rb,rg,wg1,wg2} <= '0; else begin rb<=rn; rg<=(rn>>1)^rn; wg1<=wg; wg2<=wg1; end
 assign full = wg == {~rg2[3:2], rg2[1:0]}; assign empty = rg == wg2; assign q = m[rb[2:0]];
endmodule
