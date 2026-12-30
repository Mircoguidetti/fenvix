module k5(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 function automatic signed [39:0] f(input logic signed [3:0][3:0] q); f = 40'(q) + 40'(q[1]); endfunction
 localparam P = f(16'h8000); assign y = P; assign z = P < 0; endmodule
