
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  always_comb begin g=0; unique if (s[a[2:0]+:2]==1) g=1; else if (s[a[2:0]+:4]==6) g=2; end always_comb begin h=0; if (s[a[2:0]+:2]==1) h=1; else if (s[a[2:0]+:4]==6) h=2; end
endmodule
