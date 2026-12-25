module c521000330(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 7;
 logic [3:0] r1 = 13;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r1[1]) r1 = 1; for (int i = 0; i < 4; i++) r0[i] = i[0]; end
 initial begin r1 = r1 + 1; for (int i = 0; i < 4; i++) r1[i] = i[1]; r1 = f(11); end
 wire [3:0] w = r0 + r0; wire c0 = r0 < r1; wire c1 = r1[1];
 always @(posedge clk) r0 <= r0 + 1;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always_latch if (b[1] | c1) y0 = r0;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + w;
endmodule
