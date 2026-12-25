module sync2(input c, r_n, d, output logic q); (* ASYNC_REG="TRUE" *) logic m; always_ff @(posedge c or negedge r_n) if (!r_n) {q,m}<=2'b0; else {q,m}<={m,d}; endmodule
module c3 #(parameter A=4,W=9)(input wclk, rclk, wrst_n, rrst_n, input winc, rinc, input [W-1:0] wd, output [W-1:0] rd, output logic wfull, rempty, output [A:0] occ);
 logic [W-1:0] mem [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, rq1, rq2, wq1, wq2;
 wire [A:0] wbn = wb + {{A{1'b0}}, winc & ~wfull}, rbn = rb + {{A{1'b0}}, rinc & ~rempty}; wire [A:0] wgn=(wbn>>1)^wbn, rgn=(rbn>>1)^rbn;
 always_ff @(posedge wclk) if (winc && !wfull) mem[wb[A-1:0]] <= wd; assign rd = mem[rb[A-1:0]];
 always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin {wb,wg,wq1,wq2}<='0; wfull<=0; end else begin {wb,wg}<={wbn,wgn}; {wq2,wq1}<={wq1,rg}; wfull <= wgn=={~wq2[A:A-1],wq2[A-2:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin {rb,rg,rq1,rq2}<='0; rempty<=1; end else begin {rb,rg}<={rbn,rgn}; {rq2,rq1}<={rq1,wg}; rempty <= rgn==rq2; end
 function automatic [A:0] g2b(input [A:0] g); g2b[A]=g[A]; for (int i=A-1;i>=0;i--) g2b[i]=g2b[i+1]^g[i]; endfunction
 assign occ = g2b(rq2) - rb; endmodule
