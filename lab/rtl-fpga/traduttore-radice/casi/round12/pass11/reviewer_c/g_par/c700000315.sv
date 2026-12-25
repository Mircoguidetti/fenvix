module c700000315_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = ((($unsigned((ua ** 32'(ub & 32'd7))) / $unsigned((ua ** 32'(ub & 32'd7)))) == (32'(64'(ub) * 64'(32'h80000000) >> 33) >>> (($signed({a, {(32-W){1'b0}}}) >> (sa & 32'd31)) & 32'd63))) ? ((32'sd255 % ub) << (ub & 32'd31)) : ($unsigned((32'(a) << (32'(b) & 32'd40))) / $unsigned(32'(^($signed({a, {(32-W){1'b0}}}))))));
      1: y = (sa % sa);
      default: y = 32'(64'((32'(op) >> (32'sd33 & 32'd31))) * 64'((ua ** 32'(ub & 32'd7))) >> 31);
  endcase
endmodule
module c700000315(input clk, input signed [3:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000315_u #(4) one(clk, a, b, op, y);
  c700000315_u #(15) two(clk, c, d, op, z);
endmodule
