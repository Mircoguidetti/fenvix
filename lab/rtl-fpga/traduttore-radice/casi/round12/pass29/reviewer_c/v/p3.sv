package pa; localparam logic [8:1] X = '1; endpackage
package pb; localparam logic [8:1] X = '0; endpackage
module p3(input [7:0] a, output [7:0] y);
 import pa::X;
 if (X[0]) assign y = a; else assign y = ~a;
endmodule
