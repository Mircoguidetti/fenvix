module ah5_loop_int(input clk, input rst, input we, input clr, input [2:0] wa, input d, output reg [7:0] q);
  integer k;
  always @(posedge clk or posedge rst) if (rst) q <= 0; else begin k = wa; if (we) q[k] <= d; if (clr) q <= 0; end
endmodule
