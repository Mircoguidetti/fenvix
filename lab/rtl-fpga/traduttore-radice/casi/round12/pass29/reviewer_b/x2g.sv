module x2g (input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bx0; for (genvar g = 0; g < 8; g++) if (P[1]) assign y[g] = a[g]; else assign y[g] = ~a[g]; endmodule
