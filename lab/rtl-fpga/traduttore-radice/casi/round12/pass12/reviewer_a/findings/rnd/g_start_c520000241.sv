module c520000241(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 9;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 3; if (r2[1]) r2 = 15; end
 initial begin r0 = f(15); end
 initial begin for (int i = 0; i < 4; i++) r2[i] = i[0]; r1 = 8; if (r1[1]) r2 = 3; end
 wire [3:0] w = r2 + r2; wire c0 = r1[0]; wire c1 = c0 ^ r1[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= r1 + 1;
 always @(posedge clk) r2 <= r2 + 1;
 always_latch if (a[0] & c0) y0 = r1 + b;
 always @(w) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r0 + b;
endmodule
