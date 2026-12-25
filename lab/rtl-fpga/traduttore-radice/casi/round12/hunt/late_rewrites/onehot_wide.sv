module onehot_wide(input clk, input [6:0] s, t, input e, output q, r, u);
  wire [99:0] a = (100'd1 << s) | (e ? 100'd1 << t : 100'd0);
  assign q = $onehot(a); assign r = $onehot0(a); assign u = $countones(a) == 2;
endmodule
