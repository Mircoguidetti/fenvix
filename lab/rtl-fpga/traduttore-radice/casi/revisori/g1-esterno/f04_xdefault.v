module q(input clk, input [1:0] s, input [3:0] a, output reg [3:0] o, output reg [3:0] p);
  always @(posedge clk) begin case (s) 2'd0: o <= a; 2'd1: o <= ~a; default: o <= 4'bxxxx; endcase
   p <= s[0] ? a : 4'bx; end
endmodule
