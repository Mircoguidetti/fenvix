module t(input logic clk, wclk, rclk, wrst_n, rrst_n, input logic we, re, input logic [7:0] d, output logic [7:0] q, output logic full, empty);
 logic [3:0] wb,rb,wg,rg; (* async_reg *) logic [3:0] wg1,wg2,rg1,rg2; logic [7:0] m[0:7];
 function automatic logic [3:0] b2g(input logic [3:0] b); return b^(b>>1); endfunction
 wire [3:0] wn = wb + 4'(we&!full), rn = rb + 4'(re&!empty);
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) begin {wb,wg,rg1,rg2}<='0; full<=0; end else begin wb<=wn; wg<=b2g(wn); {rg2,rg1}<={rg1,rg}; full <= b2g(wn)=={~rg2[3:2],rg2[1:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) begin {rb,rg,wg1,wg2}<='0; empty<=1; end else begin rb<=rn; rg<=b2g(rn); {wg2,wg1}<={wg1,wg}; empty <= b2g(rn)==wg2; end
 always_ff @(posedge wclk) if (we&!full) m[wb[2:0]]<=d; assign q=m[rb[2:0]];
endmodule
//C wclk=2,rclk=6@1