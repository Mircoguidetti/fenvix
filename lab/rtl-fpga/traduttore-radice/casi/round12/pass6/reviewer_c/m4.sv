module m4(input clk, input en, input [3:0] a, output [3:0] o, output reg [3:0] p);
  logic [3:0] y;
  always @* begin : b logic [3:0] t[2]; t[0] = y; t[1] = a; if (en) y = a;  end
  assign o = b.t[0]; assign p = b.t[a[0]]; 
endmodule
