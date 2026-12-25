module c521000031(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 15;
 logic [3:0] r1 = 8;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; if (r0[1]) r1 = f(12); r1 = f(2); end
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[1]; if (r2[0]) r2 = r1 + 1; end
 wire [3:0] w = r2 | r1; wire c0 = r0 < r1; wire c1 = r0[1];
 always @(negedge clk) r0 <= r1 ^ b;
 always @(posedge clk) r1 <= r1 + 1;
 always_latch if (c1) y0 = r1;
 always_comb begin y1 = r1; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r1;
endmodule
