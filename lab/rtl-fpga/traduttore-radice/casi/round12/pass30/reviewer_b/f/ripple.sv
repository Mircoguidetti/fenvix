// t - clk=2
module t(input clk, rst_n, output [5:0] q, output reg [5:0] s); genvar i; wire [6:0] c; assign c[0]=clk; generate for(i=0;i<6;i=i+1) begin:f reg r; always @(negedge c[i] or negedge rst_n) if(!rst_n) r<=0; else r<=~r; assign c[i+1]=r; assign q[i]=r; end endgenerate always @(posedge clk) s<=q; endmodule
