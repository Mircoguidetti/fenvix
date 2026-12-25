module c521000133(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 12;
 logic [3:0] r1 = 11;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = r0 ^ 1; end
 wire [3:0] w = r1 + r0; wire c0 = r1[0]; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= a;
 always_latch if (a[0] & c0) y0 = r0;
 always @(c0 or c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + w;
endmodule
