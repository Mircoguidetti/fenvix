module c521000008(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 10;
 logic [3:0] r1;
 logic [3:0] r2;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r2 = r1 + 2; end
 initial begin r2 = r1 ^ 1; r0 = 13; if (r1[0]) r2 = f(14); end
 initial begin r2 = 1; end
 wire [3:0] w = r1 + 4'd3; wire c0 = r0 < r1; wire c1 = c0 ^ r0[1];
 always @(negedge clk) r0 <= r3 ^ b;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always_latch if (c0) y0 = r1 + b;
 always @(c0 or c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
