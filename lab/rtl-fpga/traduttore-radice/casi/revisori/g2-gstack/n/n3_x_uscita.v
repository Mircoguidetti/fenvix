module q(input clk, input [1:0] s, input [3:0] a, output reg [3:0] o, output [2:0] p);
  reg [2:0] c = 0; reg [3:0] r = 0;
  always @(posedge clk) begin c <= c + 1; r <= a; end assign p = c;
  always @* begin o = 'bx; case (s) 2'd1: o = r; 2'd2: o = ~r; endcase end
endmodule
