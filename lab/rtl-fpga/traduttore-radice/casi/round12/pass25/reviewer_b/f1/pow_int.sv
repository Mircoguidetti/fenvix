module top(input signed [7:0] err, input [15:0] base, output [31:0] a, b, output signed [15:0] c);
  assign a = int'(err ** 2 + base);
  assign b = 32'($unsigned(16'($unsigned(err)) * 16'($unsigned(err)) + base));
  assign c = $signed(err * err + base);
endmodule
