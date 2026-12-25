module ratio #(parameter [7:0] OFF = 0) (input clk, input [7:0] d, input [7:0] a, output logic [7:0] y);
  always_ff @(posedge clk) y <= (d + OFF) / d ^ a;
endmodule
module t6a(input clk, input [7:0] d, a, output [7:0] y, z);
  ratio #(0) one(clk, d, a, y);
  ratio #(0) two(clk, d, a, z);
endmodule
