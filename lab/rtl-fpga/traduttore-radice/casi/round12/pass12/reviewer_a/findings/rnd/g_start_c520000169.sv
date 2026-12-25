module c520000169(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 7;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[2]) r1 = f(10); if (r0[1]) r0 = 7; end
 initial begin r0 = r0 ^ 3; end
 wire [3:0] w = r1 ^ 4'd3; wire c0 = w[3]; wire c1 = r1[2];
 always @(posedge clk) r0 <= a;
 always_latch if (b[1] | c1) y0 = a;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1;
endmodule
