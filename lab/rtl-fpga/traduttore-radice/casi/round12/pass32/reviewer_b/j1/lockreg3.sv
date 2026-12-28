module lockreg3(input clk, rst_n, input we, input [15:0] addr, wdata, output reg [1:0] st, output reg [15:0] r0,r1,r2,r3);
  always @(posedge clk or negedge rst_n) if(!rst_n) st<=0; else if(we) begin if(addr==16'h5555 && wdata==16'haa55 && st==0) st<=1; else if(addr==16'h2aaa && wdata==16'h55aa && st==1) st<=2; else if(addr==16'h1234) st<=0; end
  always @(posedge clk) if(we) case(addr) 16'h0010:r0<=wdata;16'h0020:r1<=wdata;16'h0030:r2<=wdata;16'h0040:r3<=wdata; 16'h0050: r0<=r1; 16'h0060: r1<=r2; 16'h0070: r2<=r3; endcase
endmodule
