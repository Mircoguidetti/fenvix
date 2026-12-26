module h1(input [15:0] a, output [15:0] y, z, w, v);
 localparam logic [69:0] V = 70'h2bddd6ff552fa73207; localparam logic [7:0] S = 8'hff; localparam logic [8:1] T = 8'hff; localparam logic [72:3] U = '1;
 if (V[-1]) assign y = 1; else assign y = 2;
 if (S[-1]) assign z = 1; else assign z = 2;
 if (T[0]) assign w = 1; else assign w = 2;
 if (U[2]) assign v = 1; else assign v = 2;
endmodule
