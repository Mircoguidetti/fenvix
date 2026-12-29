module sync2 #(W=4)(input clk, rst, input [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or posedge rst) if (rst) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module t(input wclk, rclk, rst, w, r, input [7:0] d, output logic [7:0] q, output full, empty);
 logic [7:0] mem [0:7]; logic [3:0] wb, wg, rb, rg, wg2, rg2; wire [3:0] wn = wb + (w & ~full), rn = rb + (r & ~empty);
 always_ff @(posedge wclk or posedge rst) if (rst) {wb, wg} <= 0; else begin wb <= wn; wg <= wn ^ (wn >> 1); end
 always_ff @(posedge rclk or posedge rst) if (rst) {rb, rg} <= 0; else begin rb <= rn; rg <= rn ^ (rn >> 1); end
 always_ff @(posedge wclk) if (w & ~full) mem[wb[2:0]] <= d; always_ff @(posedge rclk) if (r & !empty) q <= mem[rb[2:0]];
 sync2 a(wclk, rst, rg, rg2); sync2 b(.clk(rclk), .rst, .d(wg), .q(wg2)); assign full = wg == {~rg2[3:2], rg2[1:0]}, empty = rg == wg2;
endmodule
