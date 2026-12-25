module c520000028(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 0;
 logic [3:0] r2 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 5; for (int i = 0; i < 4; i++) r1[i] = i[1]; end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[0]; end
 wire [3:0] w = r2 ^ a; wire c0 = |r2; wire c1 = c0 ^ r0[1];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= r1 + 1;
 always_ff @(posedge c0) y0 <= r0 + b;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r2;
endmodule
