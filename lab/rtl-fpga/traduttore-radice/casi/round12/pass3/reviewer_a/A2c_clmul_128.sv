//C clk=2 
module clmul(input clk,input [127:0] a,b,output logic [255:0] y); always_ff @(posedge clk) begin automatic logic [255:0] t='0; for(int i=0;i<128;i++) for(int j=0;j<128;j++) t[i+j]^=a[i]&b[j]; y<=t; end endmodule
