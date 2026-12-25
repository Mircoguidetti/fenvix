module e11(input clk, input signed [3:0] a, b, input [1:0] op, input signed [31:0] u, v, output logic signed [31:0] y, z);
 function automatic signed [31:0] quot(input signed [31:0] n, d); return n / d; endfunction
 always_comb case (op)
   0: y = quot({a, 28'd0}, 32'(b));
   1: y = 32'(a) * 32'(b) + 32'sd5;
   2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
   default: y = 32'(a ^ b) | 32'h100;
  endcase
 always_ff @(posedge clk) z <= quot(u, v);
endmodule
