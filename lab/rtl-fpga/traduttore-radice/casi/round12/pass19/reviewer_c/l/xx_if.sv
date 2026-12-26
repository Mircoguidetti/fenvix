module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always @(posedge clk) if (a / a == 1) q <= d; else q <= ~d;
endmodule
