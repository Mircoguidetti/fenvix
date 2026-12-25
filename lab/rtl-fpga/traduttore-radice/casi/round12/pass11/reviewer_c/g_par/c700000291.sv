module c700000291_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_ff @(posedge clk) case (op)
      0: y <= (($unsigned(32'(b)) / $unsigned(32'(b))) << (32'(^(-32'sd1)) & 32'd63));
      default: y <= $clog2(32'(64'(ub) * 64'(32'(a)) >> 1));
  endcase
endmodule
module c700000291(input clk, input signed [1:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000291_u #(2) one(clk, a, b, op, y);
  c700000291_u #(15) two(clk, c, d, op, z);
endmodule
