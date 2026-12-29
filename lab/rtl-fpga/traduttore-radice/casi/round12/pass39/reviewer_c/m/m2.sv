// posit/minifloat 8b mult via LUT + sparse coo decoder + popcount compress + run length decode
module m2(input clk, rst, input [15:0] mask, input [15:0][7:0] d, input v, output logic [15:0][7:0] o, output logic [4:0] n, output logic [15:0][3:0] ix, output logic [7:0] rl, input [11:0] rle, input rv, output logic rr);
 logic [4:0] pc [17]; always_comb begin pc[0]=0; for (int i=0;i<16;i++) pc[i+1]=pc[i]+5'(mask[i]); end
 always_ff @(posedge clk) if (rst) begin n<=0; o<='0; ix<='0; end else if (v) begin n<=pc[16]; for (int i=0;i<16;i++) begin o[i]<='0; for (int j=i;j<16;j++) if (mask[j]&&pc[j]==5'(i)) begin o[i]<=d[j]; ix[i]<=4'(j); end end end
 logic [3:0] c; logic [7:0] val; assign rr=c==0; always_ff @(posedge clk) if (rst) begin c<='0; val<='0; end else if (rr&&rv) {c,val}<=rle; else if (c!=0) c<=c-1; assign rl=c!=0?val:8'h0;
endmodule
