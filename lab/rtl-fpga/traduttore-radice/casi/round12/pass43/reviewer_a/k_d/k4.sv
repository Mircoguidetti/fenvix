module k4s #(parameter logic signed [3:0][3:0] C = 0)(output logic signed [39:0] y, output [3:0] z); assign y = 40'(C); assign z = C[2]; endmodule
module k4(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z); k4s #(16'h8001) u(.*); endmodule
