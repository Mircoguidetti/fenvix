module x2b (input [7:0] a, output [7:0] y); localparam logic [7:0] T [2] = '{8'hxx, 8'h01}; if (T[0]) assign y = a; else assign y = ~a; endmodule
