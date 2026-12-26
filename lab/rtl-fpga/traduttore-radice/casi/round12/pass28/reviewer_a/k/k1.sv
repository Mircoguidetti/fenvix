module k1(input [15:0] a, output [15:0] w);
 localparam logic [8:1] T = 8'hff; if (T[0]) assign w = 1; else assign w = 2;
endmodule
