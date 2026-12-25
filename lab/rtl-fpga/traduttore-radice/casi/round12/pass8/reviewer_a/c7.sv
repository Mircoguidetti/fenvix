module c7(input clk, input i, input [1:0] j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [7:0] m [4]; always_latch begin if (we[0]) m[{1'b0,i}] = d[23:16]; end always_latch begin if (we[1]) m[{1'b1,i}] = d[31:24]; end
 assign y = {m[0],m[1],m[2],m[3]}; assign z = m[j];
endmodule
