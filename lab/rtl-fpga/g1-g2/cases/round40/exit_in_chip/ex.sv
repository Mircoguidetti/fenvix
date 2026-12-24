module ex(input clk, input [7:0] d, output reg [7:0] q);
  always @(posedge clk) begin q <= d; if (d == 8'd17) $exit; end
endmodule
