module m4(input logic clk, input logic we, input logic [8:0] a, input logic [7:0] ra, input logic [7:0] d, output logic [15:0] q);
 // scrittura a 8 bit, lettura a 16 (larghezze diverse)
 logic [15:0] m [200]; always_ff @(posedge clk) begin if (we) begin if (a[0]) m[a[8:1]][15:8]<=d; else m[a[8:1]][7:0]<=d; end q<=m[ra]; end
endmodule
