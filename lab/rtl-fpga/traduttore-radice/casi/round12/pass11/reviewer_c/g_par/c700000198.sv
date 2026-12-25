module c700000198_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_comb case (op)
      0: y = ($unsigned(32'(b)) / $unsigned(sb));
      default: y = ((32'h80000000 >> ($signed({a, {(32-W){1'b0}}}) & 32'd63)) - (sb % 32'(a)));
  endcase
endmodule
module c700000198(input clk, input signed [3:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000198_u #(4) one(clk, a, b, op, y);
  c700000198_u #(15) two(clk, c, d, op, z);
endmodule
