module wire_init_and_reg(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w = c; reg [3:0] r = 4'd9; always @(posedge clk) begin if (a) r <= w; q <= r; end
endmodule

