// t - clk=2
module t(input clk, input [15:0] d, input [3:0] k, output reg [4:0] first, output reg [4:0] cnt, output reg f);
 integer i; always @(posedge clk) begin : search first<=16; f<=0; for(i=0;i<16;i=i+1) if(d[i]) begin first<=i; f<=1; disable search; end end
 always @* begin cnt=0; begin:lp for(i=0;i<16;i=i+1) begin : body if(i[3:0]==k) disable lp; if(!d[i]) disable body; cnt=cnt+1; end end end
endmodule
