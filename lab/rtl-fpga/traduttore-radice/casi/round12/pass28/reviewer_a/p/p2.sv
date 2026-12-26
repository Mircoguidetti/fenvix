module p2(input [15:0] a, output [15:0] y);
 localparam logic [7:0] K [3] = '{1, 2, 3}; if (K[3] == 0) assign y = 1; else assign y = 2;
endmodule
