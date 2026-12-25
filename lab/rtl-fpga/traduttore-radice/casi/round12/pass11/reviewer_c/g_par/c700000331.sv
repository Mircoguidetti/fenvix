module c700000331_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = 32'(64'((32'(b) ^ sa)) * 64'(($unsigned(32'(a)) / $unsigned(32'(a)))) >> 33);
      1: y = 32'(64'((32'(op) ^ 32'h80000000)) * 64'((-32'sd1 >>> (ua & 32'd63))) >> 16);
      default: y = 32'(|((32'h80000000 | sa)));
  endcase
endmodule
module c700000331(input clk, input signed [2:0] a, b, input signed [8:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000331_u #(3) one(clk, a, b, op, y);
  c700000331_u #(9) two(clk, c, d, op, z);
endmodule
