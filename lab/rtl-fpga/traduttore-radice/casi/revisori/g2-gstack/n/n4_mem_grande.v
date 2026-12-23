module q(input clk, input we, input [19:0] wa, input [31:0] d, input [19:0] ra, output reg [31:0] o);
  reg [31:0] mem [0:1048575];
  always @(posedge clk) begin if (we) mem[wa] <= d; o <= mem[ra]; end
endmodule
