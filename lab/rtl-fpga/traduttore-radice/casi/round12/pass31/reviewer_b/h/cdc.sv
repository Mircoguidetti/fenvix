module gray #(parameter A=3)(input logic [A:0] b, output logic [A:0] g); assign g = b ^ (b>>1); endmodule
module afifo #(parameter W=8, A=3)(input wclk, input wrst_n, input rclk, input rrst_n, input wr, input rd, input [W-1:0] d, output [W-1:0] q, output logic full, output logic empty);
 logic [W-1:0] m[1<<A]; logic [A:0] wb,wg,rb,rg,wbn,rbn,wgn,rgn; logic [A:0] w1,w2,r1,r2;
 assign wbn = wb + (wr & ~full); assign rbn = rb + (rd & ~empty);
 gray #(A) g0(wbn,wgn); gray #(A) g1(rbn,rgn);
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) {wb,wg,full,r1,r2}<='0; else begin wb<=wbn; wg<=wgn; {r2,r1}<={r1,rg}; full<= wgn=={~r2[A:A-1],r2[A-2:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) begin {rb,rg,w1,w2}<='0; empty<=1; end else begin rb<=rbn; rg<=rgn; {w2,w1}<={w1,wg}; empty<= rgn==w2; end
 always_ff @(posedge wclk) if(wr & ~full) m[wb[A-1:0]]<=d;
 assign q = m[rb[A-1:0]];
endmodule
