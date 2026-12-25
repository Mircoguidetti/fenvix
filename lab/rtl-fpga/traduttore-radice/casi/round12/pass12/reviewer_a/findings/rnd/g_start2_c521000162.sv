module c521000162(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 6;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[1]; end
 wire [3:0] w = r2 & r2; wire c0 = r0 < r1; wire c1 = r1[3];
 always @(posedge clk) r0 <= a;
 always @(posedge clk) r1 <= a;
 always_ff @(posedge c0) y0 <= r2;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + a;
endmodule
