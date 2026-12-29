module afifo(input logic wclk,wrst_n,rclk,rrst_n, input logic wv,rr, input logic [7:0] wd, output logic full,empty, output logic [7:0] rd);
 logic [7:0] m[8]; logic [3:0] wb,wg,rb,rg,wg1,wg2,rg1,rg2; logic [3:0] wbn,rbn;
 assign wbn=wb+(wv&~full); assign rbn=rb+(rr&~empty);
 always_ff @(posedge wclk) if (wv&~full) m[wb[2:0]]<=wd;
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) {wb,wg,rg1,rg2}<='0; else begin wb<=wbn; wg<=wbn^(wbn>>1); {rg2,rg1}<={rg1,rg}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) {rb,rg,wg1,wg2}<='0; else begin rb<=rbn; rg<=rbn^(rbn>>1); {wg2,wg1}<={wg1,wg}; end
 assign full = wg=={~rg2[3:2],rg2[1:0]}; assign empty= rg==wg2; assign rd=m[rb[2:0]];
endmodule
