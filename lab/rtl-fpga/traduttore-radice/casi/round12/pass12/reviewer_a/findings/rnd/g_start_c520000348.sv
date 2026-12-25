module c520000348(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 11;
 logic [3:0] r1 = 1;
 logic [3:0] r2 = 11;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 <= r0 ^ 1; end
 initial begin r1 = r1 + 3; if (r1[1]) r0 = 9; for (int i = 0; i < 4; i++) r1[i] = i[1]; end
 wire [3:0] w = r0 ^ a; wire c0 = r1[0]; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always @(posedge clk) r1 <= r1 + 1;
 always_ff @(posedge clk or negedge c1) if (c1) y0 <= 6; else y0 <= r0;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r0;
endmodule
