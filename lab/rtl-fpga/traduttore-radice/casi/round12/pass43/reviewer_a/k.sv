//@@
module k1(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123; localparam [3:0] D = C[1]; assign y = 40'(C) + 40'(D); endmodule
//@@
module k2(input signed [15:0] x, output logic signed [39:0] y); localparam logic signed [3:0][3:0] C = 16'hf123;  assign y = 40'(C); endmodule
//@@
module k3 (input signed [15:0] x, output logic signed [39:0] y, output [3:0] z); localparam logic signed [3:0][3:0] C = 16'hf123; localparam longint D = 40'(C); assign z = C[1]; assign y = D; endmodule
//@@
module k4s #(parameter logic signed [3:0][3:0] C = 0)(output logic signed [39:0] y, output [3:0] z); assign y = 40'(C); assign z = C[2]; endmodule
module k4(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z); k4s #(16'h8001) u(.*); endmodule
//@@
module k5(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 function automatic signed [39:0] f(input logic signed [3:0][3:0] q); f = 40'(q) + 40'(q[1]); endfunction
 localparam P = f(16'h8000); assign y = P; assign z = P < 0; endmodule
//@@
module k6(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 function automatic signed [39:0] f(input logic signed [3:0][3:0] q); f = 40'(q) + 40'(q[1]); endfunction
 if (f(16'h8000) < 0) assign y = 1; else assign y = 2; assign z=0; endmodule
