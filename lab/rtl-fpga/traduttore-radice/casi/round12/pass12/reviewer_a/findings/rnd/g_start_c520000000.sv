module c520000000(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 11;
 logic [3:0] r2 = 4;
 logic [3:0] r3 = 0;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 12; r0 = r1 ^ 3; if (r3[2]) r2 = r3 ^ 1; end
 initial begin if (r2[3]) r2 = 4; r3 = 10; end
 wire [3:0] w = r2 & r3; wire c0 = r2 < r1; wire c1 = r3[1];
 always @(negedge clk) r0 <= a;
 always @(posedge clk) r1 <= r1 + 1;
 always @(negedge clk) r2 <= a;
 always_ff @(posedge c0) y0 <= r2;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
