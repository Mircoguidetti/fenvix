module timer #(parameter int TOP = 8)(input clk, input [7:0] a, output logic [7:0] q);
  always_ff @(posedge clk) q <= a + TOP;
endmodule
module t(input clk, input [7:0] a, output [7:0] q);
  localparam int unsigned N = 5;
  timer #(.TOP(type(N)'(N - 1))) u(clk, a, q);
endmodule
