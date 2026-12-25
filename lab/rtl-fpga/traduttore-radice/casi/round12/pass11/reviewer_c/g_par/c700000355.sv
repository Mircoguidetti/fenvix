module c700000355_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = ((($unsigned(ub) / $unsigned(ub)) >= ((ub <= 32'h80000000) ? ub : $signed({a, {(32-W){1'b0}}}))) ? $clog2(-32'sd1) : 32'h80000000);
      1: y = ((((-32'sd1 == 32'h80000000) ? 32'(a) : $signed({a, {(32-W){1'b0}}})) <= (32'h80000000 << (32'(op) & 32'd40))) ? ((32'h80000000 == 32'(a)) ? sa : 32'(a)) : (32'sd5 >> (32'(b) & 32'd31)));
      2: y = (ua ** 32'(ub & 32'd7));
      3: y = (~32'(a));
      default: y = (($countones(ua) < (ua ** 32'(ub & 32'd7))) ? (32'(a) << (sb & 32'd40)) : swap(32'sd255));
  endcase
endmodule
module c700000355(input clk, input signed [3:0] a, b, input signed [8:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000355_u #(4) one(clk, a, b, op, y);
  c700000355_u #(9) two(clk, c, d, op, z);
endmodule
