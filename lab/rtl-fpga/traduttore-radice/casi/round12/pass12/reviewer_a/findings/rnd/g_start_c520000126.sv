module c520000126(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1;
 logic [3:0] r2 = 4;
 logic [3:0] r3 = 3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[0]; r1 = 0; end
 initial begin r1 = 10; end
 wire [3:0] w = r0 + a; wire c0 = r2 < r2; wire c1 = ~c0;
 always @(negedge clk) r0 <= r0 + 1;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always_latch if (c1) y0 = w;
 always_comb begin y1 = r1; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r3;
endmodule
