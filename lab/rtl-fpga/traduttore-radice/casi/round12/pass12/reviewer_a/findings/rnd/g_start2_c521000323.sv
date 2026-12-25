module c521000323(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 7;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[0]) r0 = f(8); r0 = 8; r1 = 9; end
 initial begin r0 = 9; end
 initial begin r1 = 2; end
 wire [3:0] w = r0 + 4'd3; wire c0 = w == 12; wire c1 = ~c0;
 always @(negedge clk) r0 <= r0 + 1;
 always @(negedge clk) r1 <= r1 ^ b;
 always_latch if (c0) y0 = w;
 always @(c0) y1 = r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r1 + b;
endmodule
