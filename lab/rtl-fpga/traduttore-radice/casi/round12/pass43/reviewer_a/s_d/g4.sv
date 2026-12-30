module sub(input logic signed [3:0][3:0] v, output logic signed [39:0] y); assign y = 40'(v); wire [3:0] q=v[1]; endmodule
module g4(input clk, input signed [15:0] x, output logic signed [39:0] y, output [3:0] z);
 logic signed [3:0][3:0] v; assign v = x; assign z = v[2];
 always_comb case (40'(v)) 40'hff_ffff_8000: y = 1; default: y = 2; endcase
endmodule
