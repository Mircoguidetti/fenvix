module c521000220(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1;
 logic [3:0] r2 = 15;
 logic [3:0] r3 = 11;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = 13; for (int i = 0; i < 4; i++) r0[i] = i[1]; end
 wire [3:0] w = r0 | a; wire c0 = r0[0]; wire c1 = r3[0];
 always @(posedge clk) r0 <= r0 ^ b;
 always @(posedge clk) r1 <= r1 + 1;
 always @(posedge clk) r2 <= a;
 always @(posedge clk) r3 <= a;
 always_ff @(posedge clk or negedge c1) if (c1) y0 <= 7; else y0 <= r0 + b;
 always @(c0 or c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r2;
endmodule
