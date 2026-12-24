// Silent error 9. The smallest number divided by -1, both held by local variables. The result,
// 2147483648, does not fit in 32 signed bits: what is left is 32'h8000_0000. Here our answer is wrong.
module divide_smallest(input clk, input m, output logic signed [31:0] q);
  logic signed [31:0] a, b;
  always_comb begin
    a = 32'sh8000_0000; b = -32'sd1; q = 0;
    if (m) q = a / b;
  end
endmodule
