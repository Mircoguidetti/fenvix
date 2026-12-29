module icg(input clk,en,te,output gclk); reg l; always_latch if(!clk) l = en|te; assign gclk=clk&l; endmodule
module cg(input clk,rst_n,input [3:0] en,input te,se,si,input [3:0][7:0] d,output logic [3:0][7:0] q,output so);
  wire [3:0] g; genvar i; for(i=0;i<4;i++) begin:k icg c(clk,en[i],te,g[i]); 
   always_ff @(posedge g[i] or negedge rst_n) if(!rst_n) q[i]<=0; else if(se) q[i]<={q[i][6:0], i==0?si:q[i-1+(i==0)][7]}; else q[i]<=d[i]+q[(i+1)%4]; end
  assign so=q[3][7];
endmodule
