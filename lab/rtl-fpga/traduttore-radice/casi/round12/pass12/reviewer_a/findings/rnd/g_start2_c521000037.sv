module c521000037(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1 = 8;
 logic [3:0] r2;
 logic [3:0] r3 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r3[i] = i[1]; for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 initial begin r1 = 6; end
 wire [3:0] w = r3 | r3; wire c0 = r0[0]; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(negedge clk) r2 <= r2 + 1;
 always @(posedge clk) r3 <= r3 ^ b;
 always_ff @(negedge c0) y0 <= r1;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1;
endmodule
