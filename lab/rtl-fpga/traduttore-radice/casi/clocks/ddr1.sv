module ddr1(input clk, input [1:0] d1, input [1:0] d2, output [1:0] q);
  reg [1:0] r; reg [1:0] d_reg_2;
  always @(posedge clk) d_reg_2 <= d2;
  always @(posedge clk) r <= d1;
  always @(negedge clk) r <= d_reg_2;
  assign q = r;
endmodule
