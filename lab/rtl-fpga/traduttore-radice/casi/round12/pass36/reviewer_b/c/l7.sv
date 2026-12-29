module l7(input en, input [31:0] k, h, input [7:0] d, output [7:0] y);
reg [7:0] m;
always_latch if (en && k == (h ^ {h[15:0], h[31:16]}) + 32'h1357) m = d;
assign y = m;
endmodule
