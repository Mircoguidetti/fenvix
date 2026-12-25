module c700000115_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = ub;
      1: y = (~32'(op));
      2: y = (-32'sd1 * ub);
      3: y = $clog2(($unsigned($signed({a, {(32-W){1'b0}}})) / $unsigned($signed({a, {(32-W){1'b0}}}))));
      default: y = ((ua + ua) % $countones(32'(op)));
  endcase
endmodule
module c700000115(input clk, input signed [3:0] a, b, input signed [11:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000115_u #(4) one(clk, a, b, op, y);
  c700000115_u #(12) two(clk, c, d, op, z);
endmodule
