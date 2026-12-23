module string_parameter(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  parameter M = "FAST"; always @(posedge clk) if (M == "FAST") q <= d; else q <= e;
endmodule

