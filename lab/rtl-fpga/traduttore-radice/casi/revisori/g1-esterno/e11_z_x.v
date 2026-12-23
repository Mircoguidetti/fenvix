module q(input clk, input we, input [3:0] a, output reg [3:0] o, output reg [3:0] p);
  reg [3:0] h = 4'bx1x0;
  always @(posedge clk) begin if (we) h <= 4'b1xz0; o <= h; casez (a) 4'b1??0: p <= 4'bxx11; default: p <= a; endcase end
endmodule
