module c520000350(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 9;
 logic [3:0] r1 = 14;
 logic [3:0] r2 = 15;
 logic [3:0] r3 = 13;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[1]; r3 = 15; end
 wire [3:0] w = r0 | r0; wire c0 = r2[0]; wire c1 = r3[2];
 always @(posedge clk) r0 <= r1 ^ b;
 always_ff @(posedge c0) y0 <= w;
 always_comb begin y1 = r2 + b; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r0;
endmodule
