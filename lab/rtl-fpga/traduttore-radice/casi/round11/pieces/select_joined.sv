module select_joined(input clk, input [1:0] i, input [2:0] j, input [31:0] d, output reg [31:0] q, output [7:0] y, output [7:0] z, output x);
  assign y = d[{i, 3'd0} +: 8], z = d[{j, 2'b01} +: 3], x = d[{1'b1, i, 2'b10}]; always @(posedge clk) begin q[{i, 3'd4} +: 4] <= d[3:0]; q[{1'b0, j}] <= d[9]; end
endmodule
