module M_falsa_c4(input [3:0] v, input [7:0] a, input [7:0] b, input [7:0] c, input [7:0] d, output reg [7:0] y, output reg [7:0] w);
  reg [7:0] t; reg hit; integer i; wire [31:0] x = {a, b, c, d};
  always @* begin hit = 0; for (i = 0; i < 4; i = i + 1) if (v[i]) begin t = x[8*i +: 8]; hit = 1; end
    y = hit ? t : 8'h0; t = a ^ b; w = t; end
endmodule
