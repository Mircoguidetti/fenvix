module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
module e3(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 assign y = 40'(v) ; function automatic logic [3:0] h(input logic signed [3:0][3:0] q); return q[1]; endfunction wire [3:0] t2 = h(v);
endmodule
