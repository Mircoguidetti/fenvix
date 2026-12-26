module x2c (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; if (P && 1) assign y = a; else assign y = ~a; endmodule
