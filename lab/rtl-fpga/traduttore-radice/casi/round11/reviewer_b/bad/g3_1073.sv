//C clk=2
module rst_sync(input clk, input arst_n, input test, output rst_n);
 /* verilator no_inline_module */ reg a, b; always @(posedge clk or negedge arst_n) if (~arst_n) {b, a} <= 2'b00; else {b, a} <= {a, 1'b1}; assign rst_n = test ? arst_n : b; endmodule
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module clkdiv_b(input clk, input rst_n, output o); reg [1:0] c = 0; always @(posedge clk or negedge rst_n) if (!rst_n) c = 0; else c = c + 1; assign o = c[1]; endmodule
module afifo #(parameter W = 8, A = 2)(input wc, input wr_n, input push, input [W-1:0] d, input rc, input rr_n, input pop, output [W-1:0] q, output full, output empty); reg [W-1:0] mem [(1<<A)-1:0]; reg [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2; wire [A:0] wn = wb + (push & ~full); wire [A:0] rn = rb + (pop & ~empty); always @(posedge wc) if (push & ~full) mem[wb[A-1:0]] <= d; always @(posedge wc or negedge wr_n) if (!wr_n) {wb, wg} <= 0; else {wb, wg} <= {wn, (wn >> 1) ^ wn}; always @(posedge rc or negedge rr_n) if (!rr_n) {rb, rg} <= 0; else {rb, rg} <= {rn, (rn >> 1) ^ rn}; always @(posedge wc or negedge wr_n) if (!wr_n) {rq2, rq1} <= 0; else {rq2, rq1} <= {rq1, rg}; always @(posedge rc or negedge rr_n) if (!rr_n) {wq2, wq1} <= 0; else {wq2, wq1} <= {wq1, wg}; assign empty = rg == wq2; assign full = wg == {~rq2[A:A-1], rq2[A-2:0]}; assign q = mem[rb[A-1:0]]; endmodule
module rf #(parameter W = 8, N = 4)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd);
 /* verilator no_inline_module */ reg [W-1:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) m[i] <= W'(i * 7); else if (we && wa != 0) m[wa] <= wd; assign rd = (we && wa == ra && ra != 0) ? wd : m[ra]; endmodule
module fsm(input clk, input rst_n, input go, input stop, input [1:0] k, output reg busy, output reg [2:0] st, output reg pulse); localparam I = 3'd0, A = 3'd1, B = 3'd3, C = 3'd7; reg [2:0] n; always @* begin n = st; pulse = 1'b0; case (st) I: if (go) n = A; A: begin if (k == 2'd2) n = B; else if (stop) n = I; end B: begin pulse = 1'b1; n = C; end C: if (stop | &k) n = I; default: n = I; endcase end always @(posedge clk or negedge rst_n) if (!rst_n) begin st <= I; busy <= 0; end else begin st <= n; busy <= n != I; end endmodule
module arb(input clk, input rst_n, input [3:0] req, output reg [3:0] gnt); reg [1:0] p; integer i; reg f; always @* begin gnt = 0; f = 0; for (i = 0; i < 4; i = i + 1) if (!f && req[(p + i) % 4]) begin gnt[(p + i) % 4] = 1; f = 1; end end always @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (|gnt) p <= p + 1; endmodule
module g3_1073(input clk, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [36:0] o);
 wire gck1; icg_n u_gck1(clk, sel, gck1);
 wire dck2;
 clkdiv_b u_dck2(clk, rst_n, dck2);
 wire bz3;
 wire [2:0] st4;
 wire pl5;
 fsm u_bz3(dck2, rst_n, ~d[5], sel, e[1:0], bz3, st4, pl5);
 wire rn6;
 rst_sync u_rn6(clk, rst_n, ~d[5], rn6);
 wire [3:0] gn7;
 arb u_gn7(clk, rst_n, d[3:0], gn7);
 wire [7:0] rq8;
 rf u_rq8(.clk(gck1), .rst_n(rn6), .we(d[5]), .wa(e[1:0]), .wd(d), .ra(d[4:3]), .rd(rq8));
 wire [7:0] aq9;
 wire af10;
 wire ae11;
 afifo #(8, 2) u_aq9(clk, rst_n, rn6, rq8, dck2, rst_n, e[2], aq9, af10, ae11);
 reg [7:0] acc12; always @(posedge clk) acc12 <= acc12 ^ aq9;
 assign o = {dck2, bz3, st4, pl5, rn6, gn7, rq8, aq9, af10, ae11, acc12};
endmodule
