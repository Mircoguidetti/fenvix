module q(input clk, input we, input [17:0] wa, input [63:0] d, input [17:0] ra, output reg [63:0] o);
  reg [63:0] mem [0:262143];
  always @(posedge clk) begin if (we) mem[wa] <= d; o <= mem[ra]; end
endmodule
