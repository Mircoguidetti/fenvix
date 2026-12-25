module c521000018(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 11;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 3; end
 wire [3:0] w = r0 & 4'd3; wire c0 = |r0; wire c1 = ~c0;
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(negedge clk) r1 <= a;
 always_latch if (c1) y0 = a;
 always @(c0 or c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + a;
endmodule
