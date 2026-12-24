module rec9(input clk, input [2999:0] d, input [31:0] k, output reg [3:0] q);
  integer i; reg [31:0] h;
  always @(posedge clk) begin h = k; for (i=0;i<3000;i=i+1) if (d[i]) h = h ^ (32'h9e3779b9 * i); else h = h | i; q <= h[3:0]; end
endmodule
