module c521000239(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 11;
 logic [3:0] r2;
 logic [3:0] r3 = 13;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 15; if (r3[1]) r3 = 13; end
 wire [3:0] w = r3 ^ r3; wire c0 = r3[0]; wire c1 = c0 ^ r3[1];
 always @(posedge clk) r0 <= r0 + 1;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(posedge clk) r2 <= b[0] ? r2 : a;
 always_latch if (c0) y0 = r1;
 always @(posedge c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r3 + b;
endmodule
