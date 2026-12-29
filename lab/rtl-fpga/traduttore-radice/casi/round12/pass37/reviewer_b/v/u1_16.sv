// or-reduce tree and valid chain: 8 stages of a ready chain on one vector (the most common elastic pipeline)
module u1_16 #(N=16)(input clk,rst,input iv,output ir,input [7:0] d,output ov,input or_,output [7:0] q);
 logic [N-1:0] v; logic [N-1:0][7:0] x; wire [N:0] rdy; assign rdy[N]=or_; for(genvar i=0;i<N;i++) begin assign rdy[i]=~v[i]|rdy[i+1]; always_ff @(posedge clk) if(rst) v[i]<=0; else if(rdy[i]) begin v[i]<= i==0?iv:v[i-(i>0)]; x[i]<= i==0?d:x[i-(i>0)]; end end assign ir=rdy[0]; assign ov=v[N-1]; assign q=x[N-1];
endmodule
