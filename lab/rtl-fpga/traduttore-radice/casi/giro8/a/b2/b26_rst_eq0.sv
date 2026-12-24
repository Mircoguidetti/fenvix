module b26_rst_eq0(input clk, input rst_n, input [3:0] d, output reg [3:0] q);
always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) q <= 4'h5; else if (d[0]) q <= d;
endmodule
