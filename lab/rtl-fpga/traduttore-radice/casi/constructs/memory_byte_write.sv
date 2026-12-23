module memory_byte_write(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] m [0:3]; always @(posedge clk) begin if (a) m[i][7:0] <= d; if (b) m[i][15:8] <= d; q <= m[c[1:0]]; end
endmodule

