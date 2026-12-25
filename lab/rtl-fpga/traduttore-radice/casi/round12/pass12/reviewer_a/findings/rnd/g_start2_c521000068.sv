module c521000068(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1 = 15;
 logic [3:0] r2 = 4;
 logic [3:0] r3 = 3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r1[3]) r2 = 7; end
 wire [3:0] w = r2 & r0; wire c0 = |r1; wire c1 = c0 ^ r3[1];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always_latch if (c0) y0 = w;
 always @(w) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r0;
endmodule
