module e02(input signed [3:0] a, b, input [1:0] op, output logic signed [31:0] y);
 always_comb case (op)
   0: y = $signed({a, 28'd0}) / 32'(b);
   1: y = 32'(a) * 32'(b) + 32'sd5;
   2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
   default: y = 32'(a ^ b) | 32'h100;
  endcase
endmodule
