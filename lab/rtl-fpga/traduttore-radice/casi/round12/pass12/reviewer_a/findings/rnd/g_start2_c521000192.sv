module c521000192(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 12;
 logic [3:0] r1;
 logic [3:0] r2 = 14;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = r1 ^ 2; if (r2[3]) r1 = r1 ^ 2; end
 initial begin r1 = f(11); r2 = r2 ^ 1; for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 initial begin r2 = 6; for (int i = 0; i < 4; i++) r2[i] = i[1]; for (int i = 0; i < 4; i++) r0[i] = i[0]; end
 wire [3:0] w = r1 | r2; wire c0 = |r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= r2 ^ b;
 always_ff @(posedge c0) y0 <= r2;
 always_latch if (c1) y1 = y1 ^ y1 ^ r0;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r2;
endmodule
