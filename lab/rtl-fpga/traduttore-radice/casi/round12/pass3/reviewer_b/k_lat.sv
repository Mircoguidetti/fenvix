module k_lat(input clk,input [79:0] d,input [79:0] e,output reg [79:0] y);integer i;always_latch for(i=0;i<80;i=i+1) if(e[i]) y[i]=d[i]; endmodule
