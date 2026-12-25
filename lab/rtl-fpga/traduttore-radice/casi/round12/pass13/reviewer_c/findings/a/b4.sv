module b4(input clk, input rst_n, input [3:0] a, output logic [3:0] y, z);
  wire tie = 1'b1; wire nc = 1'b0;
  always_ff @(posedge clk or negedge tie) if (!tie) y <= 0; else y <= y + a;
  always_ff @(posedge clk or posedge nc) if (nc) z <= 4'd7; else z <= z ^ a;
endmodule
