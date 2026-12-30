module fifo #(parameter type T = logic [7:0], parameter D = 4, localparam A = $clog2(D)) (input wclk, rclk, wrst_n, rrst_n, input T wd, input we, re, output T rd, output full, empty);
T m [D]; logic [A:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; wire [A:0] wbn = wb + (A+1)'(we & ~full), rbn = rb + (A+1)'(re & ~empty); assign rd = m[rb[A-1:0]];
always_ff @(posedge wclk) if (we & ~full) m[wb[A-1:0]] <= wd;
always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb, wg, rg2, rg1} <= '0; else begin wb <= wbn; wg <= wbn ^ (wbn >> 1); {rg2, rg1} <= {rg1, rg}; end
always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) {rb, rg, wg2, wg1} <= '0; else begin rb <= rbn; rg <= rbn ^ (rbn >> 1); {wg2, wg1} <= {wg1, wg}; end
assign full = wg == {~rg2[A:A-1], rg2[A-2:0]}, empty = rg == wg2; endmodule
module t(input clk, ck2, ck3, rst_n, input [15:0] d, input we, re, output [15:0] q, output e, f, output logic [3:0] k);
typedef struct packed {logic [3:0] h; logic [11:0] l;} p_t; p_t x; wire e1, f2; logic g; logic r1, r2; always_ff @(posedge ck3 or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1};
always_latch if (!ck2) g = k[0]; wire gck = ck2 & g;
fifo #(p_t, 4) u(clk, ck2, rst_n, r2, d, we, ~f2 & ~e1, x, f, e1); fifo #(p_t, 8) w(ck2, ck3, rst_n, r2, x, ~e1, re, q, f2, e);
always_ff @(posedge gck or negedge rst_n) if (!rst_n) k <= 1; else k <= k + 2; 
endmodule
