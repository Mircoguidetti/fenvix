module q(input clk, input [3:0] a, output reg [3:0] o, output reg p, output reg r);
  always @(posedge clk) begin o <= (a === 4'dx) ? 4'd5 : a; p <= a === 4'b1x0x; r <= a !== 4'bxxxx; end
endmodule
