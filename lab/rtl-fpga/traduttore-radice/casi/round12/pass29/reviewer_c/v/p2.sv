package pa; localparam logic [8:1] X = '1; endpackage
module p2(input [7:0] a, output [7:0] y);
 import pa::*;
 if (X[0]) assign y = a; else assign y = ~a;
endmodule
