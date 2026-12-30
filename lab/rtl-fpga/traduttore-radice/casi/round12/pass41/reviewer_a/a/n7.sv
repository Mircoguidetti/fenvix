module e1(input logic [3:0] a, output logic [3:0] y); localparam logic [7:0] P = 8'hA5; typedef enum logic [3:0] {A = P[9:6], B = 4'd1} t; assign y = a + A; endmodule
module e2(input logic [3:0] a, output logic [3:0] y); localparam logic [7:0] P = 8'hA5; typedef enum logic [3:0] {A = P[8] ? 4'd3 : 4'd2, B = 4'd1} t; assign y = a + A; endmodule
module e3(input logic [3:0] a, output logic [3:0] y); localparam logic [7:0] P = 8'hA5; typedef enum logic [3:0] {A = 4'(P[8]), B = 4'd1} t; if (A == 0) assign y = a; else assign y = ~a; endmodule
module e4(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; if (X == 0) assign y = a; else assign y = ~a; endmodule
module e5(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 4'bx01x} t; t s; always_comb begin s = X; if (a[0]) s = A; y = s; end endmodule
module e6(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; localparam t Q = X; localparam int N = Q === 4'bxxxx ? 1 : 2; assign y = a + N; endmodule
module e7(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x, Z} t; assign y = a + A; endmodule
module e8(input logic [3:0] a, output logic [3:0] y); localparam logic [3:0] XX = 'x; typedef enum logic [3:0] {A = (XX > 1) ? 4 : 5} t; assign y = a + A; endmodule
module e9(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; typedef enum logic [3:0] {C = X == 4'd0 ? 4 : 5} u; assign y = a + C; endmodule
module e10(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; logic [(X == 0 ? 3 : 1):0] v; assign v = a; assign y = v; endmodule
module e11(input logic [3:0] a, output logic [3:0] y); localparam logic [7:0] P = 8'hA5; typedef enum logic [3:0] {A = {3'd1, P[8]}} t; assign y = a + A; endmodule
