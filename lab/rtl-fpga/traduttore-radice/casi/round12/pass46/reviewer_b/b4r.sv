module b4r (input signed [1:0][7:0] v, input signed [31:0] q, output  lt, output [7:0] e);
  assign e = v[0];
  wire signed [31:0] z = 32'(v);
  assign lt = z < q;
endmodule
