module p6(input [7:0] a, output [7:0] y); localparam logic [3:0] M = 4'b00x0; if (M[1]) assign y = a; else assign y = ~a; endmodule
