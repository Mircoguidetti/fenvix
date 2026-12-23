module param_array_packed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam logic [3:0][7:0] T = '{8'd3, 8'd200, 8'd17, 8'd99}; always @(posedge clk) q <= T[i];
endmodule

