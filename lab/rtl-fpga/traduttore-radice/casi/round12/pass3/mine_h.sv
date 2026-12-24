module h1(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] z, w; reg k;
  always @* begin k = s; z = a ^ {4{k}}; if (!k) y = y | w; end
  always @* w = z & b;
  assign o = w;
endmodule
module h2(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] z, w; reg k;
  always @* begin k = s; z = a ^ {4{k}}; if (w == 3) y = b; end
  always @* begin w = z & b; if (s) w = z + 1; end
  assign o = w;
endmodule
module h3(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] z, w; reg k;
  always_comb begin k = s; z = a ^ {4{k}}; if (w == 3) y = b; else y = 0; end
  always_comb begin w = z & b; if (s) w = z + 1; end
  assign o = w;
endmodule
module h4(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] t;
  always @* begin if (t[0]) y = b; t = a; end
  assign o = t;
endmodule
module h5(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] t;
  always @* begin if (s) y = t; t = a; end
  assign o = t;
endmodule
module h6(input clk, input [3:0] a, b, input s, output reg [3:0] y, output [3:0] o);
  reg [3:0] t;
  always @* begin if (s) y[t[1:0]] = b[0]; t = a; end
  assign o = t;
endmodule
