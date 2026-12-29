module c0(input logic [31:0] d, input logic [7:0] m0, output logic [3:0] y);
 localparam int OFF [1:4] = '{0, 2, 40, 4};
 logic [7:0] m; assign m=m0; assign y = {m[OFF[1]],m[OFF[2]],m[OFF[4]],1'b0};
endmodule
module c1(input logic [2:0] i, input logic [7:0] m0, input logic a, output logic y);
 localparam int OFF [1:4] = '{0, 2, 40, 4};
 logic [7:0] m; assign m=m0; assign y = m[i[0] + OFF[3]];
endmodule
module c2(input logic [2:0] i, input logic [7:0] m0, input logic a, output logic y);
 localparam int OFF [1:4] = '{0, 2, 40, 4};
 logic [7:0] m; assign m=m0; assign y = m[i[0] + OFF[4]];
endmodule
module c3(input logic [2:0] i, input logic [7:0] m0, input logic a, output logic y);
 localparam int OFF [0:3] = '{0, 2, 40, 4};
 logic [7:0] m; assign m=m0; assign y = m[i[0] + OFF[2]];
endmodule
module c4(input logic [2:0] i, input logic [7:0] m0, input logic a, output logic y);
 localparam int OFF [0:3] = '{0, 2, 40, 4};
 logic [7:0] m; assign m=m0; assign y = m[i[0] + OFF[3]];
endmodule
