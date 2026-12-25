module c700000175_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = (sb >>> (ua & 32'd31));
      1: y = 32'(64'(32'(|(($unsigned(32'(b)) / $unsigned(sb))))) * 64'((ua ** 32'(ub & 32'd7))) >> 33);
      2: y = (($countones(32'h80000000) >>> ($clog2(32'(a)) & 32'd31)) << (($clog2(ub) >> (32'(&(sb)) & 32'd63)) & 32'd31));
      3: y = (sb - 32'(op));
      default: y = (((~ua) != swap(32'(op))) ? (~sa) : ub);
  endcase
endmodule
module c700000175(input clk, input signed [1:0] a, b, input signed [11:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000175_u #(2) one(clk, a, b, op, y);
  c700000175_u #(12) two(clk, c, d, op, z);
endmodule
