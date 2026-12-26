module x2a (input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bxx; localparam int W = P ? 3 : 5; assign y = a >> W; endmodule
module x2b (input [7:0] a, output [7:0] y); localparam logic [7:0] T [2] = '{8'hxx, 8'h01}; if (T[0]) assign y = a; else assign y = ~a; endmodule
module x2c (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; if (P && 1) assign y = a; else assign y = ~a; endmodule
module x2d (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; if (P || 0) assign y = a; else assign y = ~a; endmodule
module x2e (input [7:0] a, output [7:0] y); typedef struct packed {logic e; logic [2:0] n;} c_t; localparam c_t C = '{e: 1'bx, n: 3}; if (C.e) assign y = a; else assign y = ~a; endmodule
module x2f (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; case (P) 1'b1: assign y = a; default: assign y = ~a; endcase endmodule
module x2g (input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bx0; for (genvar g = 0; g < 8; g++) if (P[1]) assign y[g] = a[g]; else assign y[g] = ~a[g]; endmodule
