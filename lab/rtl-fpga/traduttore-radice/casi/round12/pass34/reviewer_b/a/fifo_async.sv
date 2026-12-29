module sync2 #(parameter W=4)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q);
 logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if(!rst_n) {q,m} <= '0; else {q,m} <= {m,d};
endmodule
module t #(parameter A=3, D=9)(input logic wclk, wrst_n, rclk, rrst_n, winc, rinc, input logic [D-1:0] wdata, output logic [D-1:0] rdata, output logic wfull, rempty, output logic [A:0] lvl);
 logic [A:0] wbin,wptr,rbin,rptr,wq2,rq2, wbn,wgn,rbn,rgn, wq2b;
 logic [D-1:0] mem [0:(1<<A)-1];
 sync2 #(A+1) s1(wclk,wrst_n,rptr,wq2), s2(rclk,rrst_n,wptr,rq2);
 assign rdata = mem[rbin[A-1:0]];
 always_ff @(posedge wclk) if (winc && !wfull) mem[wbin[A-1:0]] <= wdata;
 assign wbn = wbin + (winc & ~wfull); assign wgn = (wbn>>1)^wbn;
 assign rbn = rbin + (rinc & ~rempty); assign rgn = (rbn>>1)^rbn;
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) {wbin,wptr,wfull} <= 0; else begin {wbin,wptr} <= {wbn,wgn}; wfull <= wgn == {~wq2[A:A-1],wq2[A-2:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) begin {rbin,rptr} <= 0; rempty <= 1; end else begin {rbin,rptr} <= {rbn,rgn}; rempty <= rgn == rq2; end
 always_comb begin wq2b[A] = wq2[A]; for (int i=A-1;i>=0;i--) wq2b[i] = wq2b[i+1]^wq2[i]; lvl = wbin - wq2b; end
endmodule
