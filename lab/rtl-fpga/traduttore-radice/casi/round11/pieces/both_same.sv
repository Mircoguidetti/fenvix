module both_same(input clk, input a, input b, input [7:0] d, output reg x, output y);
  assign y = ((a && d[0]) <-> (b || d[1])); always @(posedge clk) x <= ((d > 8'd40) <-> (a && b));
endmodule
