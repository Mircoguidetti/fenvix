module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
module e9(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 localparam logic signed [3:0][3:0] C = 16'hf123; localparam [3:0] D = C[1]; assign y = 40'(C) + D + x;
endmodule
