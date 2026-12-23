module case_repeated_unique(input clk, input [1:0] s, input a, output reg [5:0] q);
  localparam P = 2'd1;
  always @(posedge clk) (* keep *) unique case (s) P: q <= 1; 2'd2, 2'd3: q <= 3; 2'd1: q <= 4; default: q <= 6'h21; endcase
endmodule
