module wide(input clk,input [4095:0] d,input [511:0] be,input [6:0] r,output logic [4095:0] q,output logic [31:0] o,output logic [4095:0] sh);
 always_ff @(posedge clk) begin for(int i=0;i<512;i++) if(be[i]) q[8*i+:8]<=d[8*i+:8]; o<=q[32*r+:32]; sh<=q>>{r,3'b0}; end
endmodule
