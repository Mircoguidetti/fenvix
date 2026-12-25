module c521000129(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 3;
 logic [3:0] r1;
 logic [3:0] r2 = 13;
 logic [3:0] r3 = 13;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[0]) r3 = f(3); r3 = r2 + 1; end
 wire [3:0] w = r0 + r1; wire c0 = r2[0]; wire c1 = r3[2];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= a;
 always @(posedge clk) r2 <= b[0] ? r2 : a;
 always_latch if (b[1] | c1) y0 = a;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + w;
endmodule
