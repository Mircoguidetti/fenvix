module c521000195(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 3;
 logic [3:0] r1 = 5;
 logic [3:0] r2 = 10;
 logic [3:0] r3 = 0;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = 10; r0 = 2; r1 = 9; end
 initial begin r2 = 0; if (r3[3]) r0 = f(12); end
 wire [3:0] w = r1 & a; wire c0 = w[0]; wire c1 = r0[1];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always_latch if (a[0] & c0) y0 = a;
 always @(c0 or c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + w;
endmodule
