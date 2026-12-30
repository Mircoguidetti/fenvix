module e1(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; localparam int N = X == 0 ? 1 : 2; assign y = a + N; endmodule
module e2(input logic [3:0] a, output logic [3:0] y); localparam logic [3:0] X = 'x; if (X == 0) assign y = a; else assign y = ~a; endmodule
module e3(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 4'bxxxx} t; if (X == 0) assign y = a; else assign y = ~a; endmodule
module e4(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; parameter t M = X; if (M == A) assign y = 1; else if (M < A) assign y = a; else assign y = ~a; endmodule
module e5(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; case (X) 0: assign y = a; default: assign y = ~a; endcase endmodule
package subp; typedef enum logic [3:0] {A = 4'd3, X = 'x} t; endpackage
module e6(input logic [3:0] a, output logic [3:0] y); if (subp::X == 0) assign y = a; else assign y = ~a; endmodule
module e7(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; if (X < A) assign y = a; else assign y = ~a; endmodule
module e8(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; assign y = X == 0 ? a : ~a; endmodule
module e9(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 4'b1xxx} t; if (X[0] == 0) assign y = a; else assign y = ~a; endmodule
module e10(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; function automatic logic [3:0] f(input logic [3:0] i); return i == 0 ? 4'd1 : 4'd2; endfunction localparam logic [3:0] N = f(X); assign y = a + N; endmodule
module e11(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; for (genvar i = 0; i < 4; i++) if (i == X) assign y[i] = a[i]; else assign y[i] = ~a[i]; endmodule
