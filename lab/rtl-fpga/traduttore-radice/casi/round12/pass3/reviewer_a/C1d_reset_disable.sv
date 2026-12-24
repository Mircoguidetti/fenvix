//C clk=2 
module C1d(input clk,input rst,input [1:0] cmd,input [7:0] d,output logic [7:0] a,b); logic [7:0] m[2]; always_ff @(posedge clk) begin : p if(rst) disable p; if(cmd[0]) begin m[0]<=d; m[1]<=0; disable p; end m[0]<=m[1]; m[1]<=d; end assign a=m[0],b=m[1]; endmodule
