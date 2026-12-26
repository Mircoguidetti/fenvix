module q3(input clk, input [4:0] b, output reg [7:0] y);
 reg [4:0] t;
 always @(posedge clk) begin : B reg [4:0] k;
 integer i;
 for (i=0;i<5;i=i+1) k[i] = b[4-i];
 y <= k + 8'd1;
 end endmodule
