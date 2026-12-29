module t11c(input clk,input rst,input [31:0] r,input v,input [15:0] x,y,output [31:0] g,output any,output logic [15:0] c,output logic hit);
 assign g=r&(~r+32'd1); assign any=|r;
 always_ff @(posedge clk) begin if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
endmodule
