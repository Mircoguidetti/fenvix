module c700000013_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  always_comb case (op)
      0: y = 32'({<<3{($unsigned(32'({<<8{sa}})) / $unsigned(32'({<<8{sa}})))}});
      1: y = $clog2(sa);
      2: y = ($signed({a, {(32-W){1'b0}}}) >>> (ub & 32'd40));
      default: y = ((sb + 32'(b)) + (~32'(b)));
  endcase
endmodule
module c700000013(input clk, input signed [2:0] a, b, input signed [8:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000013_u #(3) one(clk, a, b, op, y);
  c700000013_u #(9) two(clk, c, d, op, z);
endmodule
