//C clk=2 
module A2(input clk,input [162:0] a,b,output logic [325:0] y); always_ff @(posedge clk) begin automatic logic [325:0] t='0; for(int i=0;i<163;i++) for(int j=0;j<163;j++) t[i+j]^=a[i]&b[j]; y<=t; end endmodule
