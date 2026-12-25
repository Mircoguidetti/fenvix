module c700000015_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  always_comb case (op)
      0: y = 32'(|(-32'sd1));
      1: y = ((sa << (32'(b) & 32'd31)) * (($unsigned(32'(op)) / $unsigned(32'(op))) | (ub % 32'(b))));
      2: y = ua;
      3: y = (ua & 32'(op));
      default: y = ((ua << ($signed({a, {(32-W){1'b0}}}) & 32'd31)) - 32'(64'(32'h80000000) * 64'(32'sd1) >> 1));
  endcase
endmodule
module c700000015(input clk, input signed [1:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000015_u #(2) one(clk, a, b, op, y);
  c700000015_u #(15) two(clk, c, d, op, z);
endmodule
