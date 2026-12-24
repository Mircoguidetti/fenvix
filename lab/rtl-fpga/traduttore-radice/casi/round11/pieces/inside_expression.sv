module inside_expression(input clk, input s, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg [7:0] n);
  int i; initial begin y = 0; z = 0; n = 0; end
  function automatic [7:0] inc(inout [7:0] x); x = x + 1; return x; endfunction
  always @(posedge clk) begin i = 0; i++; y <= y + i; n = n + 1; z <= s ? d : n++; end
endmodule
