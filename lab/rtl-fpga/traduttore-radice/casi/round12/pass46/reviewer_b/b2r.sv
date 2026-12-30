module b2r (input signed [1:0][7:0] v, output lt, output [7:0] e);
  assign e = v[0];
  assign lt = 32'(v) < 5;
endmodule
