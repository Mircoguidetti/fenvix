module c700000137_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_ff @(posedge clk) case (op)
      0: y <= ($clog2(32'sd32) ^ 32'($onehot(sa)));
      1: y <= (ua ** 32'(ub & 32'd7));
      2: y <= ((($unsigned(sb) / $unsigned(32'(b))) << ((-32'sd1 >>> (sb & 32'd31)) & 32'd31)) >>> (32'(64'($signed({a, {(32-W){1'b0}}})) * 64'((32'(a) << (-32'sd1 & 32'd31))) >> 16) & 32'd63));
      default: y <= 32'(64'(((ua > -32'sd1) ? sa : 32'h80000000)) * 64'($clog2(ub)) >> 31);
  endcase
endmodule
module c700000137(input clk, input signed [2:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000137_u #(3) one(clk, a, b, op, y);
  c700000137_u #(15) two(clk, c, d, op, z);
endmodule
