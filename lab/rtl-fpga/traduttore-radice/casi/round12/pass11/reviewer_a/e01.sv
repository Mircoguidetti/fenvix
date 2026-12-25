module e01u #(parameter N = 4)(input signed [N-1:0] a, input signed [3:0] b, input [1:0] op, output logic signed [31:0] y);
 always_comb case (op)
   0: y = $signed({a, {(32-N){1'b0}}}) / 32'(b);
   1: y = 32'(a) * 32'(b) + 32'sd5;
   2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
   default: y = 32'(a ^ b) | 32'h100;
  endcase
endmodule
module e01(input signed [3:0] a, b, input [1:0] op, input [15:0] c, output signed [31:0] y, z);
 e01u #(4) tiny (.a(a), .b(b), .op(op), .y(y));
 e01u #(16) big (.a(c), .b(b), .op(op), .y(z));
endmodule
