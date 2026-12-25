module c700000014_u #(parameter W = 4) (input clk, input signed [W-1:0] a, input signed [W-1:0] b, input [2:0] op, output logic signed [31:0] y);
  wire signed [31:0] sa = 32'(a), sb = 32'(b); wire [31:0] ua = {{(32-W){1'b0}}, a}, ub = {{(32-W){1'b0}}, b};
  always_ff @(posedge clk) case (op)
      0: y <= 32'(64'((32'({<<4{32'h80000000}}) >> (32'({<<1{-32'sd1}}) & 32'd40))) * 64'(((~$signed({a, {(32-W){1'b0}}})) % $clog2(-32'sd1))) >> 16);
      1: y <= ($signed({a, {(32-W){1'b0}}}) + 32'h80000000);
      2: y <= (($unsigned(32'(op)) / $unsigned(32'h80000000)) * (32'h80000000 << (ua & 32'd40)));
      3: y <= 32'({<<2{(ua ** 32'(ub & 32'd7))}});
      default: y <= 32'(64'(ub) * 64'($clog2(32'(a))) >> 16);
  endcase
endmodule
module c700000014(input clk, input signed [3:0] a, b, input signed [14:0] c, d, input [2:0] op, output logic signed [31:0] y, z);
  c700000014_u #(4) one(clk, a, b, op, y);
  c700000014_u #(15) two(clk, c, d, op, z);
endmodule
