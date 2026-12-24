module g18(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] n;
  always_ff @(posedge clk) begin n = a; m = '{n++, 8'd3}; m = '{n++, 8'd9}; y <= m[0]; z <= n ^ m[1]; end
endmodule
