module c521000298(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1 = 4;
 logic [3:0] r2;
 logic [3:0] r3 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = r2 + 2; end
 initial begin r2 = 8; for (int i = 0; i < 4; i++) r2[i] = i[1]; end
 initial begin r3 = r2 ^ 3; r1 = f(4); for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 wire [3:0] w = r1 + a; wire c0 = |r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(negedge clk) r2 <= r2 ^ b;
 always @(negedge clk) r3 <= a;
 always_ff @(posedge c0) y0 <= r0;
 always_comb begin y1 = r3; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r0;
endmodule
