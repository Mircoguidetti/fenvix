
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb begin g=0; unique if (a[1:0]==2'b11) g=1; else if (a[7:0]==8'h13) g=2; else g=3; end always_comb begin h=0; if (a[1:0]==2'b11) h=1; else h=3; end
endmodule
