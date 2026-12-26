// old style, as from a vendor
`timescale 1ns/1ps
module fifo_async (wclk, wrst_n, winc, wdata, wfull, awfull, rclk, rrst_n, rinc, rdata, rempty, rcount);
parameter DSIZE = 8; parameter ASIZE = 4; localparam DEPTH = 1 << ASIZE;
input wclk, wrst_n, winc, rclk, rrst_n, rinc; input [DSIZE-1:0] wdata; output wfull, awfull, rempty; output [DSIZE-1:0] rdata; output [ASIZE:0] rcount;
reg wfull, awfull, rempty; reg [DSIZE-1:0] mem [0:DEPTH-1]; reg [ASIZE:0] wbin, wptr, rbin, rptr, wq1, wq2, rq1, rq2; wire [ASIZE:0] wbn, wgn, rbn, rgn; reg [ASIZE:0] wb2; integer k;
assign #1 rdata = mem[rbin[ASIZE-1:0]];
always @(posedge wclk) if (winc && !wfull) mem[wbin[ASIZE-1:0]] <= #1 wdata;
assign wbn = wbin + (winc & ~wfull), wgn = (wbn >> 1) ^ wbn, rbn = rbin + (rinc & ~rempty), rgn = (rbn >> 1) ^ rbn;
always @(posedge wclk or negedge wrst_n) if (!wrst_n) {wbin, wptr, wq1, wq2} <= 0; else {wbin, wptr, wq2, wq1} <= {wbn, wgn, wq1, rptr};
always @(posedge rclk or negedge rrst_n) if (!rrst_n) {rbin, rptr, rq1, rq2} <= 0; else {rbin, rptr, rq2, rq1} <= {rbn, rgn, rq1, wptr};
always @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wfull <= 1'b0; awfull <= 1'b0; end else begin wfull <= wgn == {~wq2[ASIZE:ASIZE-1], wq2[ASIZE-2:0]}; awfull <= (wbn - g2b(wq2)) >= DEPTH - 2; end
always @(posedge rclk or negedge rrst_n) if (!rrst_n) rempty <= 1'b1; else rempty <= (rgn == rq2);
always @(rq2) begin wb2[ASIZE] = rq2[ASIZE]; for (k = ASIZE - 1; k >= 0; k = k - 1) wb2[k] = wb2[k+1] ^ rq2[k]; end assign rcount = wb2 - rbin;
function [ASIZE:0] g2b; input [ASIZE:0] g; integer i; begin g2b[ASIZE] = g[ASIZE]; for (i = ASIZE-1; i >= 0; i = i-1) g2b[i] = g2b[i+1] ^ g[i]; end endfunction
endmodule
module arb (clk, rst, req, lock, gnt, idx); parameter N = 6; input clk, rst; input [N-1:0] req; input lock; output reg [N-1:0] gnt; output reg [2:0] idx; reg [N-1:0] mask; reg [2*N-1:0] dbl; integer i; reg found;
always @* begin dbl = {req, req & mask}; gnt = 0; idx = 0; found = 0; begin : look for (i = 0; i < 2*N; i = i + 1) if (dbl[i]) begin gnt[i % N] = 1'b1; idx = i % N; found = 1; disable look; end end end
always @(posedge clk) if (rst) mask <= {N{1'b1}}; else if (found & ~lock) mask <= ~((gnt - 1) | gnt); endmodule
module old (input wclk, rclk, rst_n, input [5:0] req, input lock, rinc, input [47:0] d, output full, af, empty, output [7:0] q, output [4:0] c, output [5:0] gnt); wire [2:0] ix; wire w = |req; reg [7:0] m; always @* case (ix) 0: m = d[7:0]; 1: m = d[15:8]; 2: m = d[23:16]; 3: m = d[31:24]; 4: m = d[39:32]; default: m = d[47:40]; endcase
arb #(6) a(.clk(wclk), .rst(~rst_n), .req(req), .lock(lock | full), .gnt(gnt), .idx(ix)); fifo_async #(8, 4) f(wclk, rst_n, w, m, full, af, rclk, rst_n, rinc, q, empty, c); endmodule
