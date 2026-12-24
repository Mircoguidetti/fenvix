//C clk=2,rclk=6@1
module b_afifo(input clk, input rclk, input rst_n, input push, input pop, input [7:0] din, output [7:0] dout, output full, output empty);
 reg [7:0] mem [0:7]; reg [3:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; wire [3:0] wbn = wb + (push & ~full), rbn = rb + (pop & ~empty); assign dout = mem[rb[2:0]]; assign empty = rg == wg2; assign full = wg == {~rg2[3:2], rg2[1:0]};
 always @(posedge clk) if (push & ~full) mem[wb[2:0]] <= din;
 always @(posedge clk or negedge rst_n) if (!rst_n) {wb, wg, rg1, rg2} <= 0; else begin wb <= wbn; wg <= wbn ^ (wbn >> 1); rg1 <= rg; rg2 <= rg1; end
 always @(posedge rclk or negedge rst_n) if (!rst_n) {rb, rg, wg1, wg2} <= 0; else begin rb <= rbn; rg <= rbn ^ (rbn >> 1); wg1 <= wg; wg2 <= wg1; end endmodule
