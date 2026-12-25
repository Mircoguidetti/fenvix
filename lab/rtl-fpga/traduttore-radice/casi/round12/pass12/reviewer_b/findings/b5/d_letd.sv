//T d_letd
module d_letd(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
let mx(p,q) = (p > q) ? p : q; assign y = mx(a,b); assign z = mx(a+1,b);
endmodule
