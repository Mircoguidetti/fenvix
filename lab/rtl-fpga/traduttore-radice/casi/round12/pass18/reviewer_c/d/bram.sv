module t(input clk, input [3:0] a, b, input [15:0] d, input [1:0] be, output reg [15:0] q, r); reg [15:0] m [0:15]; integer i; initial for (i=0;i<16;i=i+1) m[i] = i*3;
 always @(posedge clk) begin for (i=0;i<2;i=i+1) if (be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; q <= m[a]; end always @(posedge clk) r <= m[b]; endmodule
