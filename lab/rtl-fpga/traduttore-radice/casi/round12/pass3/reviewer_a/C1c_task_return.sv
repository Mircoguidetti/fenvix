//C clk=2 
module C1c(input clk,input rst,input [1:0] cmd,input [7:0] d,output logic [7:0] a,b); logic [7:0] m[2]; task automatic step(); if(rst) return; if(cmd==1) begin m[0]<=d; return; end if(cmd==2) begin m[1]<=d; return; end m[0]<=m[1]; m[1]<=m[0]; endtask always_ff @(posedge clk) step(); assign a=m[0],b=m[1]; endmodule
