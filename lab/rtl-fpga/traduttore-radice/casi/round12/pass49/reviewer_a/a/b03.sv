//TOP t
//C clk=2@0,rclk=6@1
// async fifo with gray pointers, dual-bank buffer with byte enables, credits
module fifo #(parameter W=8, A=2) (input wclk, rclk, wrst_n, rrst_n, input push, input [W-1:0] d, input pop, output logic [W-1:0] q, output full, empty);
 logic [W-1:0] m [1<<A]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; wire [A:0] wn = wb + (A+1)'(push & ~full), rn = rb + (A+1)'(pop & ~empty);
 always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb, wg, r1, r2} <= '0; else begin wb <= wn; wg <= wn ^ (wn >> 1); r1 <= rg; r2 <= r1; end
 always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) {rb, rg, w1, w2} <= '0; else begin rb <= rn; rg <= rn ^ (rn >> 1); w1 <= wg; w2 <= w1; end
 always_ff @(posedge wclk) if (push & ~full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; assign full = wg == {~r2[A:A-1], r2[A-2:0]}; assign empty = rg == w2; endmodule
module t(input clk, rclk, rst_n, input push, pop, sel, input [3:0] be, input [31:0] d, input [2:0] wa, ra, output logic [31:0] q, output logic [31:0] bq, output full, empty);
 logic [1:0] rs; always_ff @(posedge rclk or negedge rst_n) if (!rst_n) rs <= 0; else rs <= {rs[0], 1'b1};
 fifo #(32, 2) f(.wclk(clk), .rclk, .wrst_n(rst_n), .rrst_n(rs[1]), .push, .d, .pop, .q, .full, .empty);
 logic [3:0][7:0] bank [2][8]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (be[i]) bank[sel][wa][i] <= d[8*i +: 8];
 always_ff @(posedge rclk) bq <= bank[~sel][ra];
endmodule
