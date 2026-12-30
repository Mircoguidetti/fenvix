module b2 (input signed [1:0][7:0] v, output lt, output [7:0] e);
  assign lt = 32'(v) < 5;
  assign e = v[0];
endmodule
