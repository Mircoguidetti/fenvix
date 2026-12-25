module c521000291(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 10;
 logic [3:0] r1 = 6;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[0]; if (r0[0]) r1 = 0; r1 = 10; end
 wire [3:0] w = r1 ^ r1; wire c0 = r1[0]; wire c1 = ~c0;
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= a;
 always @(posedge clk) r2 <= r0 ^ b;
 always_latch if (c0) y0 = w;
 always @(c0 or c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r2;
endmodule
