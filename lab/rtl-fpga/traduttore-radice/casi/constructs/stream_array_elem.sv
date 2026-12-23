module stream_array_elem(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [11:0] m [0:3]; always @(posedge clk) begin m[i] <= {<<{d}}; q <= m[i ^ 1]; end
endmodule

