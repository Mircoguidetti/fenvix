// top rst_n clk=2,fclk=6@1
module icg(input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module rsync(input logic clk, arst_n, tm, output logic rst_n); logic [1:0] r; always_ff @(posedge clk or negedge arst_n) if (!arst_n) r<=2'b00; else r<={r[0],1'b1}; assign rst_n = tm ? arst_n : r[1]; endmodule
module afifo #(parameter W=16, A=3) (input logic wc, wr_n, w, input logic [W-1:0] wd, output logic full, input logic rc, rr_n, r, output logic [W-1:0] rd, output logic empty);
 logic [W-1:0] m [1<<A]; logic [A:0] wb, wg, rb, rg, w1, w2, r1, r2; wire [A:0] wbn = wb + (w & ~full); wire [A:0] wgn = (wbn>>1)^wbn; wire [A:0] rbn = rb + (r & ~empty); wire [A:0] rgn = (rbn>>1)^rbn;
 always_ff @(posedge wc) if (w & ~full) m[wb[A-1:0]] <= wd; assign rd = m[rb[A-1:0]];
 always_ff @(posedge wc or negedge wr_n) if (!wr_n) begin wb<=0; wg<=0; r1<=0; r2<=0; full<=0; end else begin wb<=wbn; wg<=wgn; r1<=rg; r2<=r1; full <= wgn == {~r2[A:A-1], r2[A-2:0]}; end
 always_ff @(posedge rc or negedge rr_n) if (!rr_n) begin rb<=0; rg<=0; w1<=0; w2<=0; empty<=1; end else begin rb<=rbn; rg<=rgn; w1<=wg; w2<=w1; empty <= rgn == w2; end
endmodule
module top(input logic clk, fclk, rst_n, tm, en, input logic [15:0] d, input logic v, output logic [31:0] acc, output logic full, output logic [7:0] n);
 logic g, r1, r2, e; logic [15:0] q; icg i(.clk(fclk), .en(en), .te(tm), .gclk(g)); rsync a(.clk(clk), .arst_n(rst_n), .tm, .rst_n(r1)); rsync b(.clk(fclk), .arst_n(rst_n), .tm, .rst_n(r2));
 afifo f(.wc(clk), .wr_n(r1), .w(v), .wd(d), .full, .rc(g), .rr_n(r2), .r(1'b1), .rd(q), .empty(e));
 always_ff @(posedge g or negedge r2) if (!r2) begin acc<='0; n<='0; end else if (!e) begin acc <= acc + q; n <= n + 1'b1; end
endmodule
