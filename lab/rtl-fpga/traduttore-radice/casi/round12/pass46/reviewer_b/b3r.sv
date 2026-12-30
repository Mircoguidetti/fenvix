module b3r (input signed [1:0][7:0] v, input signed [31:0] q, output [31:0] lt, output [7:0] e);
  assign e = v[0];
  assign lt = $signed(32'(v)) * q;
endmodule
