module e5(input clk,rst_n,input [7:0] d,input v,output logic [7:0] q,output r,output logic v2,input r2,output logic [7:0] sk);
 // skid buffer, async low reset, with latch-based ram
 logic full; logic [7:0] b; assign r=~full; assign v2=v|full; assign q=full?b:d;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) full<=0; else if(v&&r&&!r2) begin full<=1; b<=d; end else if(r2) full<=0;
 logic [7:0] lt[4]; logic [1:0] wa; logic we; always_ff @(posedge clk) begin wa<=d[1:0]; we<=v; end
 logic [7:0] dd; always_ff @(posedge clk) dd<=d; for(genvar i=0;i<4;i++) always_latch if(!clk&&we&&wa==i) lt[i]=dd; assign sk=lt[d[3:2]];
endmodule
