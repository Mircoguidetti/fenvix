
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  always_comb begin g=0; unique if ({a[1:0],c}==1) g=1; else if ({a[2:0],c}==4) g=2; end always_comb begin h=0; if ({a[1:0],c}==1) h=1; else if ({a[2:0],c}==4) h=2; end
endmodule
