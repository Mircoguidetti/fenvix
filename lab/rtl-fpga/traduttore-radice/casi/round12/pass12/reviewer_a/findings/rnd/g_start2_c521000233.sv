module c521000233(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 8;
 logic [3:0] r1 = 3;
 logic [3:0] r2 = 5;
 logic [3:0] r3 = 6;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = 3; for (int i = 0; i < 4; i++) r2[i] = i[1]; if (r2[0]) r0 = 3; end
 initial begin r1 = 9; r3 = 11; end
 wire [3:0] w = r0 & r1; wire c0 = r1[0]; wire c1 = c0 ^ r3[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(posedge c0) y0 <= w;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + w;
endmodule
