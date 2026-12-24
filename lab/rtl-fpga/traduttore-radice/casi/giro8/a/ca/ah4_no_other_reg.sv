module ah4_no_other_reg(input clk, input rst, input en, input clr, input [7:0] a, output reg [7:0] q);
  reg t;
  always @(posedge clk or posedge rst) if (rst) q <= 0; else begin t = en & a[0]; if (t) q <= q + a; if (clr) q <= 0; end
endmodule
