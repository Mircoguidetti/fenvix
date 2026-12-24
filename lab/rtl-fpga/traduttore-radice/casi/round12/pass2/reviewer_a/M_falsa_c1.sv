module M_falsa_c1(input s1, input s2, input [15:0] a, input [15:0] b, input [15:0] c, output reg [15:0] y, output reg [15:0] z);
  reg [15:0] tmp;
  always @* begin if (s1) tmp = a; else if (s2) tmp = b;
    y = (s1 | s2) ? tmp : 16'd0; tmp = c; z = tmp + 1; end
endmodule
