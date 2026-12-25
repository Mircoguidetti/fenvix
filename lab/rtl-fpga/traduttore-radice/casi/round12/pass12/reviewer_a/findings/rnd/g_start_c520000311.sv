module c520000311(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 13;
 logic [3:0] r1;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[3]) r1 = r1 + 1; end
 initial begin r2 = r2 + 2; end
 initial begin r0 = 12; for (int i = 0; i < 4; i++) r2[i] = i[0]; end
 wire [3:0] w = r1 & 4'd3; wire c0 = w == 11; wire c1 = ~c0;
 always @(negedge clk) r0 <= r1 ^ b;
 always_latch if (a[0] & c0) y0 = r1;
 always @(c0) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r2;
endmodule
