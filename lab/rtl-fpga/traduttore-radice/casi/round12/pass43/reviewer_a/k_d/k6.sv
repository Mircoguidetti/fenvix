module k6(input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 function automatic signed [39:0] f(input logic signed [3:0][3:0] q); f = 40'(q) + 40'(q[1]); endfunction
 if (f(16'h8000) < 0) assign y = 1; else assign y = 2; assign z=0; endmodule
