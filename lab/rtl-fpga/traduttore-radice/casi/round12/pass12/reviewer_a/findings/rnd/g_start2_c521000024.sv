module c521000024(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 14;
 logic [3:0] r1 = 5;
 logic [3:0] r2 = 11;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = r2 + 1; end
 initial begin if (r2[1]) r0 = r0 + 3; r0 = f(5); end
 initial begin r1 = 0; for (int i = 0; i < 4; i++) r2[i] = i[0]; if (r0[0]) r0 = 4; end
 wire [3:0] w = r0 ^ a; wire c0 = r2[0]; wire c1 = c0 ^ r2[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= a;
 always_ff @(negedge c0) y0 <= r2;
 always_comb begin y1 = r1 + b; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r2 + b;
endmodule
