module d1(input clk, input [3:0] a, output logic [3:0] y, z, output logic v);
  logic e = 0; wire w = e; initial e <= 1; initial y = w ? 4'd3 : 4'd9; initial z = e ? 4'd3 : 4'd9;
  always_ff @(posedge clk) begin y <= y + a; z <= z ^ a; v <= e; end
endmodule
