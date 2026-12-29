module t(input clk, input [7:0] d, input en, output reg [15:0] q);
always @(posedge clk) for (int i=0;i<8;i++) if (i>0) q[i*2+:2] <= q[i*2-2+:2]; else q[1:0] <= d[1:0];
endmodule
