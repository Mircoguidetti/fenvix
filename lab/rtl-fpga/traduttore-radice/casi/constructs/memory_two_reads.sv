module memory_two_reads(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] m [3:0]; always @(posedge clk) begin if (a) m[i] <= d; q <= {m[c[1:0]], m[c[3:2]]}; end
endmodule

