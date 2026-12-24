module jj3(input clk, input [7:0] req, input [2:0] p, output logic [15:0] t);
  // the low half is made from one bit of the high half, that another process makes
  always_comb begin t[7:0] = '0; if (t[8 + p]) t[p] = 1'b1; end
  always_comb t[15:8] = req & ~(req - 1);
endmodule
