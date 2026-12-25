module c520000359(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1;
 logic [3:0] r2 = 5;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[1]) r2 = 10; if (r0[2]) r0 = r1 + 3; end
 initial begin if (r0[1]) r1 = r1 ^ 2; r0 = f(14); for (int i = 0; i < 4; i++) r1[i] = i[1]; end
 wire [3:0] w = r0 + r0; wire c0 = r2 < r2; wire c1 = r2[0];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always @(posedge clk) r2 <= r2 ^ b;
 always_ff @(negedge c0) y0 <= r1;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r0;
endmodule
