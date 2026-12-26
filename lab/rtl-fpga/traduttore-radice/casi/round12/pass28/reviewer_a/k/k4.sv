module k4(input [15:0] a, output [15:0] w);
 localparam logic [72:3] U = '1; if (U[2]) assign w = 1; else assign w = 2;
endmodule
