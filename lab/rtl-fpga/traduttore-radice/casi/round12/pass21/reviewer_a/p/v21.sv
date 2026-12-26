
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  always_comb begin g=0; unique if ($signed(a)==-1) g=1; else if (a==255) g=2; end always_comb begin h=0; if ($signed(a)==-1) h=1; else if (a==255) h=2; end
endmodule
