module c521000316(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1 = 14;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; r2 = 15; end
 initial begin r2 = 1; if (r2[3]) r0 = f(7); end
 initial begin r0 = 11; end
 wire [3:0] w = r0 | r2; wire c0 = r0 < r1; wire c1 = r1[3];
 always @(posedge clk) r0 <= r0 ^ b;
 always @(posedge clk) r1 <= a;
 always @(posedge clk) r2 <= r0 ^ b;
 always_latch if (b[1] | c1) y0 = w;
 always_latch if (c1) y1 = y1 ^ y1 ^ r0;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + w;
endmodule
