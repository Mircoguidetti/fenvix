module ag8_integer(input clk, input rst, input en, input clr, input [7:0] a, output reg [7:0] q, output reg [3:0] p);
  integer k;
  always @(posedge clk or posedge rst) if (rst) begin q <= 0; p <= 0; end else begin k = a[2:0]; if (en) q[k] <= a[7]; if (clr) q <= 0; p <= k; end
endmodule
