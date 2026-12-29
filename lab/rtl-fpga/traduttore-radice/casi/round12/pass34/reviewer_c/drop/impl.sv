module t(input clk, input [7:0] d, input en, output reg [15:0] q);
for (genvar i=0;i<8;i++) always @(posedge clk) q[i*2+:2] <= {2{(i>0) -> (q[i*2-1-:2]==1)}};
endmodule
