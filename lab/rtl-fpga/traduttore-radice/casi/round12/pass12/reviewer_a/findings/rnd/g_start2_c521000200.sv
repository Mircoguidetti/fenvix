module c521000200(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 3;
 logic [3:0] r1 = 14;
 logic [3:0] r2;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = f(7); r1 = f(1); for (int i = 0; i < 4; i++) r3[i] = i[1]; end
 wire [3:0] w = r1 + r0; wire c0 = r0 < r1; wire c1 = r1[2];
 always @(posedge clk) r0 <= r0 + 1;
 always @(posedge clk) r1 <= r1 + 1;
 always @(negedge clk) r2 <= b[0] ? r2 : a;
 always @(posedge clk) r3 <= a;
 always_latch if (c0) y0 = w;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r0;
endmodule
