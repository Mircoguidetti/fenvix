module m10(input clk, input signed [3:0] a, input signed [3:0] b, input [1:0] op, output logic signed [31:0] y);
 // the divider of a small ALU that works on numbers aligned to the left
 always_comb case (op)
   0: y = $signed({a, 28'd0}) / 32'(b);
   1: y = 32'(a) * 32'(b) + 32'sd5;
   2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
   default: y = {28'd0, a ^ b} | 32'h100;
  endcase
endmodule
