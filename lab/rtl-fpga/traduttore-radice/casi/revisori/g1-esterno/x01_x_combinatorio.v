// forma di PicoRV32 (alu_out = 'bx prima di un case senza default)
module q(input clk, input [2:0] s, input [3:0] a, b, output reg [3:0] o);
  reg [3:0] y;
  always @* begin y = 4'bx; case (1'b1) s[0]: y = a; s[1]: y = b; endcase end
  always @(posedge clk) o <= y;
endmodule
