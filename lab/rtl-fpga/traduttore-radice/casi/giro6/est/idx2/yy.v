module yy(input clk, input [2:0] s, output reg y);
  reg [32:1] v = 0; always @(posedge clk) begin v <= {v[31:1], s[0]}; y <= v[s]; end
endmodule
