module t(input wclk, rclk, input wrst_n, rrst_n, input winc, rinc, input [7:0] wdata, output [7:0] rdata, output logic wfull, rempty);
 logic [3:0] wbin, wptr, rbin, rptr, wq1, wq2, rq1, rq2; logic [7:0] mem[0:7];
 wire [3:0] wbn = wbin + (winc & ~wfull), wgn = (wbn>>1)^wbn; wire [3:0] rbn = rbin + (rinc & ~rempty), rgn = (rbn>>1)^rbn;
 always_ff @(posedge wclk) if (winc && !wfull) mem[wbin[2:0]] <= wdata; assign rdata = mem[rbin[2:0]];
 always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wbin,wptr,wq1,wq2,wfull} <= 0; else begin wbin<=wbn; wptr<=wgn; {wq2,wq1} <= {wq1,rptr}; wfull <= wgn == {~wq2[3:2], wq2[1:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin {rbin,rptr,rq1,rq2} <= 0; rempty <= 1; end else begin rbin<=rbn; rptr<=rgn; {rq2,rq1} <= {rq1,wptr}; rempty <= rgn == rq2; end
endmodule
