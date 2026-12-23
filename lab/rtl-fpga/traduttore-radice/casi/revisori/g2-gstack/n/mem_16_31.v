module q(input clk, input we, input [15:0] wa, input [31:0] d, input [15:0] ra, output reg [31:0] o);
  reg [31:0] mem [0:65535];
  always @(posedge clk) begin if (we) mem[wa] <= d; o <= mem[ra]; end
endmodule
