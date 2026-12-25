module a0(input clk, input signed [31:0] a, b, output logic signed [31:0] y);
  always_ff @(posedge clk) y <= a / b;
endmodule
