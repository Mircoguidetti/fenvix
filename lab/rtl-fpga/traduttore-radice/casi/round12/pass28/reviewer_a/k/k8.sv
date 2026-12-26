module k8(input [15:0] a, output [15:0] w);
 localparam logic [7:0] T = 8'hff; if (T[8]) assign w = 1; else assign w = 2;
endmodule
