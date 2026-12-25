`define T1 {"A", 4'b1x0z}
module x1(input clk, input rst, input [3:0] d, output reg [3:0] q);
localparam [3:0] L = $bits(`T1);
always @(posedge clk) if (rst) q <= 0; else q <= q + d + L;
endmodule
