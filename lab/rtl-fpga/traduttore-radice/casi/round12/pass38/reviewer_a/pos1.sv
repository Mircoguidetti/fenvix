module p0(input logic [15:0] v0, input logic [3:0] i, input logic [15:0] sel, output logic y);
 logic [7:-8] v; assign v=v0; assign y = v[i - 4'd8];
endmodule
module p1(input logic [15:0] v0, input logic [3:0] i, input logic [15:0] sel, output logic y);
 logic [7:-8] v; assign v=v0; assign y = (sel == 16'h1234) ? v[i - 4'd8] : 1'b0;
endmodule
module p2(input logic [15:0] v0, input logic [3:0] i, input logic [15:0] sel, output logic y);
 logic [7:-8] v; assign v=v0; assign y = (sel < 16'h1234) ? v[i - 4'd8] : 1'b0;
endmodule
module p3(input logic [15:0] v0, input logic signed [3:0] i, input logic [15:0] sel, output logic y);
 logic [7:-8] v; assign v=v0; assign y = v[i];
endmodule
module p4(input logic [15:0] v0, input logic signed [3:0] i, input logic [15:0] sel, output logic y);
 logic [7:-8] v; assign v=v0; assign y = (sel == 16'h1234) ? v[i] : 1'b0;
endmodule
