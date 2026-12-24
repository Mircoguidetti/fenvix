//C clk=2
module a_stream(input [31:0] d, output [31:0] a, output [31:0] b, output [31:0] c, output [15:0] e);
 assign a = {<<{d}}; assign b = {<<8{d}}; assign c = {<<3{d}}; assign {>>{e}} = d[15:0] ^ 16'h1;
endmodule
