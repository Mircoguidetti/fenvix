module e25_rst_reduce(input clk, input [1:0] rst, input [3:0] d, output reg [3:0] q); always @(posedge clk or posedge rst[1]) if (rst[1]) q <= 5; else q <= d;
endmodule
