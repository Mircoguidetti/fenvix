module t(input clk, input [7:0] a, output reg [7:0] q);
wire [7:0] z = 0;
always @(posedge clk) if (a > (8'd5 % z + 8'd3)) q <= a; else q <= 1;
endmodule
