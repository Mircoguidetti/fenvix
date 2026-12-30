module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
module e1(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 typedef struct packed {logic signed [3:0][3:0] f; logic [3:0] g;} s_t; s_t s; assign s = {v, 4'd1}; wire [3:0] t2 = s.f[1]; assign y = 40'(s.f) + t2;
endmodule
