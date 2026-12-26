//C wclk=2,rclk=6@1 wrst_n,rrst_n
module gray(input wclk, wrst_n, rclk, rrst_n, input winc, rinc, input [7:0] wd, output [7:0] rd, output reg full, empty);
  reg [7:0] m [0:7]; reg [3:0] wb, wp, rb, rp, w1, w2, r1, r2; wire [3:0] wbn = wb + (winc & ~full), rbn = rb + (rinc & ~empty), wgn = (wbn >> 1) ^ wbn, rgn = (rbn >> 1) ^ rbn;
  always @(posedge wclk) if (winc && !full) m[wb[2:0]] <= wd; assign rd = m[rb[2:0]];
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb, wp} <= 0; else {wb, wp} <= {wbn, wgn}; always @(posedge rclk or negedge rrst_n) if (!rrst_n) {rb, rp} <= 0; else {rb, rp} <= {rbn, rgn};
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, rp}; always @(posedge rclk or negedge rrst_n) if (!rrst_n) {w2, w1} <= 0; else {w2, w1} <= {w1, wp};
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) full <= 0; else full <= wgn == {~r2[3:2], r2[1:0]}; always @(posedge rclk or negedge rrst_n) if (!rrst_n) empty <= 1; else empty <= rgn == w2;
endmodule
