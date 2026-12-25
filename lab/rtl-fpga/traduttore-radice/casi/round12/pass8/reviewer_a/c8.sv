module c8(input clk, input i, input [1:0] j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [7:0] m [6]; always_latch begin if (we[0]) m[{1'b0,j}] = d[23:16]; end always_ff @(posedge clk) begin if (we[1]) m[{2'b10,i}] <= d[31:24]; end
 assign y = {m[0],m[1],m[2],m[3]}; assign z = {m[4],m[5]};
endmodule
