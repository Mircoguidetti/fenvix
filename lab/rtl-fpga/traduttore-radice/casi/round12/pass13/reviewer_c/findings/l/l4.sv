module l4(input clk, input rst_n, input [3:0] a, output logic [3:0] q);
  wire tie = 1'b1; 
  always_ff @(posedge clk or posedge tie) if (tie) q <= 4'd5; else q <= q + a;
endmodule
