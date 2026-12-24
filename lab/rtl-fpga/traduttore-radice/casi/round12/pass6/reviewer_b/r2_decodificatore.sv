module m(input [1:0] s, input [7:0] a, output reg [7:0] o, output reg v); initial {v,o} = 9'h1ff; always @* begin v = 0; o = 0; case (s) 0: o = a; 1: begin o = 8'h11; v = 1; end endcase end endmodule
module r2_decodificatore(input clk, input [7:0] a, output [7:0] z, output [1:0] w, output reg [7:0] y);
 wire [7:0] q; m u(.s(2'd1), .a(a), .o(z), .v(w[0])); m x(.s(2'd3), .a(a), .o(q), .v(w[1])); always @(posedge clk) y <= z ^ q ^ a;
endmodule
