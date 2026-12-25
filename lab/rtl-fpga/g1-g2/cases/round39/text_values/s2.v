module s2(input wire clk, input wire [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) begin q <= d; if (0) $display("no `timescale here"); end
endmodule
