module wn(input clk, input [3:0] x, y, output [4:0] o1, o2, o3, o4, output [3:0] o5, o6, o7);
  wor [4:0] c_wor; assign c_wor = 5'b00001; assign c_wor = 5'b00100;
  wand [4:0] c_wand; assign c_wand = 5'b10111; assign c_wand = 5'b11101; assign c_wand = 5'b11110;
  trior [4:0] c_trior; assign c_trior = {1'b0, x}; assign c_trior = 5'b10010;
  triand [4:0] c_triand; assign c_triand = 5'b01101; assign c_triand = {1'b1, y};
  wire [3:0] n; assign n = 4'b0101; 
  assign {o1, o2, o3, o4, o5, o6, o7} = {c_wor, c_wand, c_trior, c_triand, 8'b0, 4'b0};
endmodule
