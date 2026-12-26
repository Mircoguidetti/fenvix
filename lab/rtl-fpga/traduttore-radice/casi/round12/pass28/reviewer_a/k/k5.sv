module k5(input [15:0] a, output [15:0] w);
 localparam logic [69:0] V = 70'h2bddd6ff552fa73207; if (V[-1]) assign w = 1; else assign w = 2;
endmodule
