module b1r (input signed [1:0][7:0] v, input [3:0] k, output lt, output [31:0] sh, output [31:0] mu, output [7:0] e, output lt2, output [31:0] sh2);
  assign e = v[0];
  assign lt = $signed(32'(v)) < 5;
  assign sh = $signed(32'(v)) >>> 2;
  assign mu = int'(32'(v)) / 3;
endmodule
