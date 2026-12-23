module case_complete_comb(input clk, input [1:0] i, input [7:0] d, output reg [15:0] q);
  reg [7:0] t; always @* case (i) 0: t = d; 1: t = ~d; 2: t = 5; 3: t = 6; endcase
  always @(posedge clk) q <= t;
endmodule
