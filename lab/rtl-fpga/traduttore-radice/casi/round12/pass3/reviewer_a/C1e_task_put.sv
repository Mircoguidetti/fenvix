//C clk=2 rst
module v1(input clk,rst,input [3:0] a,b,output logic [3:0] y,z); logic [3:0] m[2]; task automatic put(input logic i,input [3:0] x); if(x==0) return; if(x==1) begin m[i]<=~x; return; end m[i]<=x; endtask always_ff @(posedge clk) begin if(rst) begin m[0]<=0; m[1]<=0; end else begin put(0,a); put(1,b); end end assign y=m[0],z=m[1]; endmodule
