module default_clocking_none(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  parameter type T = logic [3:0]; T t; always @(posedge clk) begin t <= d; q <= t; end
endmodule

