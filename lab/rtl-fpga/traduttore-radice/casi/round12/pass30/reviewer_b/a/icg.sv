// t - clk=2
module icg(input clk, en, te, output gclk); reg l; always @(clk or en or te) if(!clk) l = en|te; assign gclk = clk & l; endmodule
module t(input clk, rst_n, input [3:0] en, input te, input [7:0] d, output [31:0] q, output reg [7:0] sum);
 genvar i; generate for(i=0;i<4;i=i+1) begin:b wire g; reg [7:0] r; icg c(clk,en[i],te,g); always @(posedge g or negedge rst_n) if(!rst_n) r<=i; else r<= i==0 ? d : b[(i+3)%4].r + i; assign q[8*i+:8]=r; end endgenerate
 always @(posedge clk) sum <= q[7:0]+q[15:8]+q[23:16]+q[31:24];
endmodule
