module b27_rst_and_sync(input clk, input rst, input clr, input [3:0] d, output reg [3:0] q);
always @(posedge clk or posedge rst) if (rst || clr) q <= 4'h5; else q <= d;
endmodule
