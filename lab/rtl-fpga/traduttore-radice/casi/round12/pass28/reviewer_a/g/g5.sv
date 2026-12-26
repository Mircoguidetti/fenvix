//C clk=2
module g5(input clk, input [15:0] a, output logic [7:0] y, z, w, u);
 function automatic logic [7:0] f(input logic [5:0] x); return x[3 +: 6]; endfunction
 localparam logic [5:0] P = 6'h2d; localparam logic [7:0] Q = P[3 +: 6];
 assign y = f(a); assign z = Q; assign w = P[4 +: 4]; localparam logic [7:0] R = f(6'h2d); assign u = R;
endmodule
