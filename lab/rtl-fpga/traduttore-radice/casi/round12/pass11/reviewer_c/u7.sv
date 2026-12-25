module unit #(parameter W = 4) (input signed [W-1:0] a, input signed [W-1:0] b, input [1:0] op, output logic signed [31:0] y);
  always_comb case (op)
    0: y = $signed({a, {(32-W){1'b0}}}) / 32'(b);
    1: y = 32'(a) * 32'(b) + 32'sd5;
    2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
    default: y = {{(32-W){1'b0}}, a ^ b} | 32'h100;
  endcase
endmodule
module u7(input clk, input signed [3:0] a, b, input signed [11:0] c, d, input [1:0] op, output logic signed [31:0] y, z, input [31:0] m, n, input [4:0] s, output logic [31:0] w);
  unit #(4) small_one(.a(a), .b(b), .op(op), .y(y));
  unit #(12) large_one(.a(c), .b(d), .op(op), .y(z));
  always_ff @(posedge clk) w <= (~32'(m != n)) >> s;
endmodule
