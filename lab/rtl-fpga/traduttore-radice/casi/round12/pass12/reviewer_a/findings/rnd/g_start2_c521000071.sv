module c521000071(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 10;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 12; r0 = 2; end
 initial begin r0 = 10; end
 initial begin r0 = 2; end
 wire [3:0] w = r0 ^ r1; wire c0 = |r1; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge c0) y0 <= r1 + b;
 always_latch if (c1) y1 = y1 ^ y1 ^ a;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1 + b;
endmodule
