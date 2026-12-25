module unit #(parameter W = 12) (input signed [W-1:0] a, input signed [W-1:0] b, input [1:0] op, output logic signed [31:0] y);
  always_comb case (op)
    0: y = $signed({a, {(32-W){1'b0}}}) / 32'(b);
    1: y = 32'(a) * 32'(b) + 32'sd5;
    default: y = 32'(a) - 32'(b);
  endcase
endmodule
module t4(input clk, input signed [11:0] a, b, c, d, input [1:0] op, output logic signed [31:0] y, z);
  unit one(.a(a), .b(b), .op(op), .y(y));
  unit two(.a(c), .b(d), .op(op), .y(z));
endmodule
