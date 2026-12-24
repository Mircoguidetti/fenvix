module c29_wide_write(input clk, input [7:0] a, input [4:0] i, input we, output reg [255:0] q); always @(posedge clk) if (we) q[i*8 +: 8] <= a;
endmodule
