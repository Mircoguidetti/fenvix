module huge_shift_sel(input clk, input [63:0] a, output [31:0] q, r);
  wire [39:0] n = 40'h2_0000_0003;
  assign q = a[40:9] >> n;
  assign r = a[50:19] << n;
endmodule
