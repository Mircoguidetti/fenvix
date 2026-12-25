module c700000324_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  function automatic logic [31:0] swap(input [31:0] v); swap = {<<4{v}}; endfunction
  always_ff @(posedge clk) case (op)
      0: y <= (32'(op) << (((32'(b) << (sb & 32'd40)) * ((ua <= 32'sd0) ? 32'(b) : sb)) & 32'd63));
      1: y <= ((32'(64'(32'(op)) * 64'(32'sd32) >> 1) >= (32'h80000000 - ua)) ? (32'h80000000 >>> (ub & 32'd31)) : (~32'h80000000));
      2: y <= (32'(op) * -32'sd1);
      default: y <= ((($signed({a, {(32-W){1'b0}}}) * ua) <= (~sa)) ? ua : ($unsigned(32'(b)) / $unsigned(sb)));
  endcase
endmodule
module c700000324(input clk, input signed [1:0] a, b, input signed [11:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000324_u #(2) one(clk, a, b, op, y);
  c700000324_u #(12) two(clk, c, d, op, z);
endmodule
