// asynchronous fifo with generated clock regs, reset both edges, tri state none; always @* with =; casex; default x
module h5(input clk,arst,srst,input [3:0] op,input [15:0] a,b,output reg [15:0] y,output reg [3:0] f,output wire z);
 reg [16:0] t; always @* begin t=17'bx; casez(op) 4'b000?: t={1'b0,a}+(op[0]?~b:b)+op[0]; 4'b001?: t=op[0]?a&b:a|b; 4'b01??: case(op[1:0]) 0:t=a<<b[3:0]; 1:t=a>>b[3:0]; 2:t=$signed(a)>>>b[3:0]; 3:t={a[14:0],a[15]}; endcase 4'b1???: t=op[2:0]*a; endcase end
 always @(posedge clk or posedge arst) if(arst) begin y<=16'hffff; f<=0; end else if(srst) y<=0; else begin y<=t[15:0]; f<={t[16],t[15],t[15:0]==0,^t[7:0]}; end assign z=~|y;
endmodule
