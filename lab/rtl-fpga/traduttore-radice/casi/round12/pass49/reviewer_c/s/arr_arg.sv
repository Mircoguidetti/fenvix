//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic logic [7:0] mx(input logic [7:0] x [4]); mx = 0; foreach (x[i]) if (x[i] > mx) mx = x[i]; endfunction logic [7:0] i [4]; assign i = '{a, b, a, b}; assign y = mx(i); assign z = 0;
endmodule
