module C1f_mezzo_vettore(input clk, input s, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg [7:0] t);
  // C1 dentro un vettore: solo alcuni bit
  always @* begin y = a; if (s) t[3:0] = a[3:0]; else y[7:4] = t[3:0]; t[3:0] = b[3:0]; t[7:4] = a[7:4]; end
endmodule
