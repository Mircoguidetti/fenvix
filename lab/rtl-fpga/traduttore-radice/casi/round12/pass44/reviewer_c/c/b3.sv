// two clocks: async fifo with gray pointers, reset synchroniser, clock gate latch, scan chain, perf counters with snapshot
module icg (input wire ck, en, te, output wire gck); reg l; always @(ck or en or te) if (!ck) l <= en | te; assign gck = ck & l; endmodule
module rstsync (input wire ck, arst_n, tm, output wire rst_n); reg [1:0] f; always @(posedge ck or negedge arst_n) if (!arst_n) f <= 2'b00; else f <= {f[0], 1'b1}; assign rst_n = tm ? arst_n : f[1]; endmodule
module sync2 #(parameter W = 4) (input wire ck, rn, input wire [W-1:0] d, output wire [W-1:0] q); reg [W-1:0] s [1:0]; always @(posedge ck or negedge rn) if (!rn) begin s[0] <= 0; s[1] <= 0; end else begin s[1] <= s[0]; s[0] <= d; end assign q = s[1]; endmodule
module afifo #(parameter W = 16, A = 3) (input wire wck, wrn, w, input wire [W-1:0] d, output reg full, input wire rck, rrn, r, output wire [W-1:0] q, output reg empty, output reg [A:0] rcnt);
  reg [W-1:0] m [0:(1<<A)-1]; reg [A:0] wb, wg, rb, rg; wire [A:0] wgs, rgs; wire [A:0] wbn, wgn, rbn, rgn;
  assign wbn = wb + (w & ~full); assign wgn = (wbn >> 1) ^ wbn; assign rbn = rb + (r & ~empty); assign rgn = (rbn >> 1) ^ rbn;
  function [A:0] g2b; input [A:0] g; integer i; begin g2b[A] = g[A]; for (i = A-1; i >= 0; i = i - 1) g2b[i] = g2b[i+1] ^ g[i]; end endfunction
  always @(posedge wck) if (w && !full) m[wb[A-1:0]] <= d;
  always @(posedge wck or negedge wrn) if (!wrn) {wb, wg, full} <= 0; else {wb, wg, full} <= {wbn, wgn, wgn == {~rgs[A:A-1], rgs[A-2:0]}};
  always @(posedge rck or negedge rrn) if (!rrn) begin {rb, rg} <= 0; empty <= 1'b1; rcnt <= 0; end else begin {rb, rg} <= {rbn, rgn}; empty <= rgn == wgs; rcnt <= g2b(wgs) - rbn; end
  assign q = m[rb[A-1:0]];
  sync2 #(A+1) u1 (wck, wrn, rg, rgs); sync2 #(.W(A+1)) u2 (.ck(rck), .rn(rrn), .d(wg), .q(wgs));
endmodule
module b3 (input wire cka, ckb, arst_n, tm, se, si, en, input wire w, r, input wire [15:0] d, output wire [31:0] q, output wire full, empty, output wire so, output reg [23:0] snap, input wire snapreq);
  wire ra, rb, gck; reg [23:0] c_cyc, c_stall, c_x; reg [31:0] acc; reg [7:0] cfg; wire [3:0] rc;
  rstsync r0 (cka, arst_n, tm, ra), r1 (ckb, arst_n, tm, rb);
  icg u_g (.ck(ckb), .en(en & ~empty), .te(se), .gck(gck));
  wire [15:0] fq;
  afifo f (cka, ra, w, d, full, ckb, rb, r & en, fq, empty, rc);
  always @(posedge gck or negedge rb) if (!rb) acc <= 0; else if (se) acc <= {acc[30:0], cfg[7]}; else if (r) acc <= acc + $signed(fq) * $signed({1'b0, cfg});
  always @(posedge ckb or negedge rb) if (!rb) cfg <= 8'h5a; else if (se) cfg <= {cfg[6:0], si}; else if (rc > 4'd4) cfg <= cfg ^ rc;
  assign so = acc[31]; assign q = acc;
  always @(posedge cka or negedge ra) if (!ra) begin c_cyc <= 0; c_stall <= 0; end else begin c_cyc <= c_cyc + 1; if (w & full) c_stall <= c_stall + 1; end
  reg [2:0] sr; always @(posedge ckb or negedge rb) if (!rb) begin sr <= 0; snap <= 0; end else begin sr <= {sr[1:0], snapreq}; if (sr[2] ^ sr[1]) snap <= {c_stall[11:0], c_cyc[11:0]}; end
endmodule
