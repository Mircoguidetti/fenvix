module t(input clk, input [7:0] d, input en, output reg [15:0] q);
wire [15:0] w; for (genvar i=0;i<8;i++) assign w[i*2+:2] = {2{i!=0}} & q[i*2-1-:2]; always @(posedge clk) q <= w ^ d;
endmodule
