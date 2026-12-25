module c521000350(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1 = 12;
 logic [3:0] r2 = 12;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[1]; end
 wire [3:0] w = r1 | a; wire c0 = |r0; wire c1 = c0 ^ r2[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(negedge c0) y0 <= r2;
 always_latch if (c1) y1 = y1 ^ y1 ^ a;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
