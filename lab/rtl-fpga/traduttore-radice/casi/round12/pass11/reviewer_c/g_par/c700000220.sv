module c700000220_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_ff @(posedge clk) case (op)
      0: y <= ($unsigned(($unsigned(32'sd32) / $unsigned($signed({a, {(32-W){1'b0}}})))) / $unsigned((sa ^ sa)));
      1: y <= $clog2($signed({a, {(32-W){1'b0}}}));
      default: y <= swap((ua ** 32'(ub & 32'd7)));
  endcase
endmodule
module c700000220(input clk, input signed [2:0] a, b, input signed [8:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000220_u #(3) one(clk, a, b, op, y);
  c700000220_u #(9) two(clk, c, d, op, z);
endmodule
