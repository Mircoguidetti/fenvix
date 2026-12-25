//T d_red
module d_red(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = &a / &a; assign z = {7'b0,(|a)} / {7'b0,(|a)};
endmodule
