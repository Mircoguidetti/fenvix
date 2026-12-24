//C clk=2,clk2=4
module rst_sync(input clk, input arst_n, input test, output rst_n); reg a, b; always @(posedge clk or negedge arst_n) if (~arst_n) {b, a} <= 2'b00; else {b, a} <= {a, 1'b1}; assign rst_n = test ? arst_n : b; endmodule
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module clkdiv_b(input clk, input rst_n, output o); reg [1:0] c = 0; always @(posedge clk or negedge rst_n) if (!rst_n) c = 0; else c = c + 1; assign o = c[1]; endmodule
module afifo #(parameter W = 8, A = 2)(input wc, input wr_n, input push, input [W-1:0] d, input rc, input rr_n, input pop, output [W-1:0] q, output full, output empty); reg [W-1:0] mem [(1<<A)-1:0]; reg [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2; wire [A:0] wn = wb + (push & ~full); wire [A:0] rn = rb + (pop & ~empty); always @(posedge wc) if (push & ~full) mem[wb[A-1:0]] <= d; always @(posedge wc or negedge wr_n) if (!wr_n) {wb, wg} <= 0; else {wb, wg} <= {wn, (wn >> 1) ^ wn}; always @(posedge rc or negedge rr_n) if (!rr_n) {rb, rg} <= 0; else {rb, rg} <= {rn, (rn >> 1) ^ rn}; always @(posedge wc or negedge wr_n) if (!wr_n) {rq2, rq1} <= 0; else {rq2, rq1} <= {rq1, rg}; always @(posedge rc or negedge rr_n) if (!rr_n) {wq2, wq1} <= 0; else {wq2, wq1} <= {wq1, wg}; assign empty = rg == wq2; assign full = wg == {~rq2[A:A-1], rq2[A-2:0]}; assign q = mem[rb[A-1:0]]; endmodule
module ram_2p(input ca, input wa, input [2:0] aa, input [7:0] da, input cb, input [2:0] ab, output reg [7:0] qb); reg [7:0] m [0:7]; reg [2:0] ar; always @(posedge ca) if (wa) m[aa] <= da; always @(posedge cb) ar <= ab; always @* qb = m[ar]; endmodule
module timer(input clk, input rst_n, input ld, input [7:0] v, output reg irq, output [7:0] c); reg [7:0] t; always @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 8'hff; irq <= 0; end else if (ld) begin t <= v; irq <= 0; end else if (t != 0) begin t <= t - 1; irq <= t == 1; end assign c = t; endmodule
module arb(input clk, input rst_n, input [3:0] req, output reg [3:0] gnt); reg [1:0] p; integer i; reg f; always @* begin gnt = 0; f = 0; for (i = 0; i < 4; i = i + 1) if (!f && req[(p + i) % 4]) begin gnt[(p + i) % 4] = 1; f = 1; end end always @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (|gnt) p <= p + 1; endmodule
module ddr_out(input clk, input rst_n, input [1:0] d, output q); reg a, b; always @(posedge clk or negedge rst_n) if (!rst_n) a <= 0; else a <= d[0] ^ b; always @(negedge clk or negedge rst_n) if (!rst_n) b <= 0; else b <= d[1] ^ a; assign q = a ^ b; endmodule
module sr(input s, input r, output reg q); always @* if (r) q = 0; else if (s) q = 1; endmodule
module g3_1054(input clk, input clk2, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [50:0] o);
 wire [7:0] aq1;
 wire af2;
 wire ae3;
 afifo #(8, 3) u_aq1(clk2, rst_n, sel, (e & d), clk2, rst_n, d[5], aq1, af2, ae3);
 wire dck4;
 clkdiv_b u_dck4(clk, rst_n, dck4);
 wire [7:0] pq5;
 ram_2p u_pq5(clk2, af2, e[2:0], (aq1 + d), clk2, e[6:4], pq5);
 wire sr6;
 sr u_sr6(af2, ~rst_n, sr6);
 wire [3:0] gn7;
 arb u_gn7(dck4, rst_n, pq5[3:0], gn7);
 wire [7:0] pq8;
 ram_2p u_pq8(dck4, af2, aq1[2:0], (d & pq5), dck4, e[6:4], pq8);
 wire dd9;
 ddr_out u_dd9(dck4, rst_n, {~en, ae3}, dd9);
 wire gck10; icg_n u_gck10(clk2, ae3, gck10);
 wire irq11;
 wire [7:0] tc12;
 timer u_irq11(gck10, rst_n, af2, d, irq11, tc12);
 wire rn13;
 rst_sync u_rn13(clk, rst_n, 1'b0, rn13);
 reg [7:0] acc14; always @(posedge clk2) acc14 <= acc14 ^ pq5;
 assign o = {aq1, af2, ae3, dck4, pq5, sr6, gn7, pq8, dd9, irq11, tc12, rn13, acc14};
endmodule
