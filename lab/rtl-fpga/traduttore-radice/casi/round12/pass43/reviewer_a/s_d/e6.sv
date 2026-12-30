module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
module e6(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 logic signed [1:0][1:0][3:0] w; assign w = v; wire [3:0] t2 = w[1][0]; assign y = 40'(w[1]);
endmodule
