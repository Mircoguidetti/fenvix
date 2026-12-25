module c520000220(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[2]) r0 = 1; r1 = 6; end
 initial begin if (r0[3]) r0 = f(9); r1 = 9; end
 wire [3:0] w = r0 & r1; wire c0 = r0 < r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 15; else y0 <= a;
 always_latch if (c1) y1 = y1 ^ y1 ^ r0;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + w;
endmodule
