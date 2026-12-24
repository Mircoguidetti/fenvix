module l_dn(input clk,input [2:0] n,output reg [7:0] c);integer i;always @(posedge clk) begin i=n; do begin c<=c+1; i=i-1; end while(i>0); end endmodule
