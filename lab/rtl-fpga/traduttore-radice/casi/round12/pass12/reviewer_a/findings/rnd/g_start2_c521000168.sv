module c521000168(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r0[1]) r1 = 0; end
 initial begin r1 = r1 + 1; r1 = 15; end
 wire [3:0] w = r1 | r1; wire c0 = w == 9; wire c1 = ~c0;
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_latch if (c0) y0 = w;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1 + b;
endmodule
