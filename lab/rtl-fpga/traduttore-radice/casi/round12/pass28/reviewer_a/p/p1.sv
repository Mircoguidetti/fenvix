module p1(input [15:0] a, output [15:0] y);
 localparam logic X = 1'bx; if (X) assign y = 1; else assign y = 2;
endmodule
