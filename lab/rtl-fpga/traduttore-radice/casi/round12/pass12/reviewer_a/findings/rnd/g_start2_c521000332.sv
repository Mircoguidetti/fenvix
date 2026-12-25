module c521000332(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 14;
 logic [3:0] r1 = 10;
 logic [3:0] r2 = 6;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[1]; r1 = r2 ^ 3; end
 initial begin r1 = r0 ^ 2; for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 initial begin r0 = 9; if (r1[0]) r0 = 2; end
 wire [3:0] w = r2 + r0; wire c0 = r0 < r1; wire c1 = c0 ^ r2[1];
 always @(posedge clk) r0 <= r2 ^ b;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(posedge clk) r2 <= r2 ^ b;
 always_latch if (c0) y0 = r2 + b;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r2 + b;
endmodule
