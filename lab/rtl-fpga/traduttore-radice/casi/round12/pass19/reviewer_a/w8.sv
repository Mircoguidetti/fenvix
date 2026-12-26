module w8(input clk, input [7:0] a, output [31:0] q); logic [7:0] v [0:3]; function automatic [7:0] g(input int k); return v[k]; endfunction
  always_ff @(posedge clk) v = '{a, g(0), g(1), g(2)}; assign q = {v[0], v[1], v[2], v[3]}; endmodule
module w8b(input clk, input [7:0] a, output [31:0] q); logic [7:0] v [0:3];
  always_ff @(posedge clk) v = '{a, v[0], v[1], v[2]}; assign q = {v[0], v[1], v[2], v[3]}; endmodule
