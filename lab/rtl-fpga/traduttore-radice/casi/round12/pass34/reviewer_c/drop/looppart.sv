module t(input clk, input [7:0] d, input en, output reg [15:0] q);
always @(posedge clk) for (int i=0;i<8;i++) q[i*2+:2] <= i==0 ? d[1:0] : q[i*2-1-:2];
endmodule
