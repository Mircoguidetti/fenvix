module cnt(input clk, output logic [7:0] q);
 logic en; initial begin en = 1; en <= 0; end
 logic [7:0] y; always_latch if (en) y = 8'd5;
 always_ff @(posedge clk) q <= y + 1;
endmodule
module sh(input clk, input [7:0] m, n, input [4:0] s, output logic [31:0] o);
 logic [31:0] yy; always_ff @(posedge clk) yy <= (~32'(m != n)) >> s;
 assign o = yy;
endmodule
module nb5(input clk, input [7:0] m, n, input [4:0] s, output [7:0] p, output [31:0] q);
 cnt u(clk, p); sh v(clk, m, n, s, q);
endmodule
