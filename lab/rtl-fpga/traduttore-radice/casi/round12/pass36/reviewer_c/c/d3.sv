// two clocks async fifo, clock gating with latch, scan, reset sync
module sync2 #(parameter int W = 1, STAGES = 2, parameter logic [W-1:0] R = '0)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q);
  (* ASYNC_REG = "TRUE" *) logic [STAGES-1:0][W-1:0] s;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= {STAGES{R}}; else s <= {s[STAGES-2:0], d};
  assign q = s[STAGES-1];
endmodule
module cg(input logic clk, en, te, output logic gclk);
  logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l;
endmodule
module rst_sync(input logic clk, arst_n, scan_mode, scan_rst_n, output logic rst_n);
  logic [2:0] r; always_ff @(posedge clk or negedge arst_n) if (!arst_n) r <= '0; else r <= {r[1:0], 1'b1};
  assign rst_n = scan_mode ? scan_rst_n : r[2];
endmodule
module afifo #(parameter int W = 16, A = 3)(input logic wclk, wrst_n, winc, input logic [W-1:0] wdata, output logic wfull, input logic rclk, rrst_n, rinc, output logic [W-1:0] rdata, output logic rempty, output logic [A:0] wlevel);
  logic [W-1:0] mem [0:(1<<A)-1]; logic [A:0] wb, wg, rb, rg, wq, rq;
  wire [A:0] wbn = wb + (A+1)'(winc & ~wfull); wire [A:0] wgn = (wbn >> 1) ^ wbn; wire [A:0] rbn = rb + (rinc & ~rempty); wire [A:0] rgn = (rbn >> 1) ^ rbn;
  always_ff @(posedge wclk) if (winc && !wfull) mem[wb[A-1:0]] <= wdata;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb <= 0; wg <= 0; wfull <= 0; end else begin wb <= wbn; wg <= wgn; wfull <= wgn == {~rq[A:A-1], rq[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb <= 0; rg <= 0; rempty <= 1; end else begin rb <= rbn; rg <= rgn; rempty <= rgn == wq; end
  sync2 #(A+1) u0(.clk(wclk), .rst_n(wrst_n), .d(rg), .q(rq)); sync2 #(.W(A+1)) u1(.clk(rclk), .rst_n(rrst_n), .d(wg), .q(wq));
  assign rdata = mem[rb[A-1:0]];
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  assign wlevel = wb - g2b(rq);
endmodule
module d3(input logic clk_a, clk_b, arst_n, en_a, te, scan_mode, scan_rst_n, input logic [15:0] d, input logic v, r, output logic [15:0] q, output logic full, empty, output logic [3:0] lvl, output logic [15:0] acc, output logic [7:0] ga);
  logic ra, rb, gc; rst_sync ua(clk_a, arst_n, scan_mode, scan_rst_n, ra); rst_sync ub(.clk(clk_b), .rst_n(rb), .*);
  cg uc(.clk(clk_a), .en(en_a), .te, .gclk(gc));
  always_ff @(posedge gc or negedge ra) if (!ra) ga <= '0; else ga <= ga + 1'b1;
  afifo f(.wclk(clk_a), .wrst_n(ra), .winc(v), .wdata(d ^ {2{ga}}), .wfull(full), .rclk(clk_b), .rrst_n(rb), .rinc(r), .rdata(q), .rempty(empty), .wlevel(lvl));
  always_ff @(posedge clk_b or negedge rb) if (!rb) acc <= '0; else if (r && !empty) acc <= acc + q;
endmodule
