module c521000306(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = f(7); r2 = f(12); if (r0[2]) r0 = r2 + 2; end
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; r2 = 0; end
 initial begin if (r1[3]) r0 = 13; r0 = 4; r0 = r2 ^ 1; end
 wire [3:0] w = r1 + r2; wire c0 = w == 5; wire c1 = ~c0;
 always @(posedge clk) r0 <= r2 ^ b;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always_latch if (c0) y0 = r2;
 always_comb begin y1 = r1; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r0;
endmodule
