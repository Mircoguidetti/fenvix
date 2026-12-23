module q(input clk, input rst, input a, input [7:0] x, output reg [7:0] r);
  reg s = 1'b1; always @(posedge clk) if (rst) begin r <= 0; s <= 1'b1; end else begin if (a & s) r <= x; s <= a; end
endmodule
