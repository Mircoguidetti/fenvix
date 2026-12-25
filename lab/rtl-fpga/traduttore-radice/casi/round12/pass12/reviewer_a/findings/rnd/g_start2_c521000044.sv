module c521000044(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 1; r1 = r0 ^ 2; end
 wire [3:0] w = r1 ^ r0; wire c0 = r0 < r1; wire c1 = r0[3];
 always @(negedge clk) r0 <= a;
 always_latch if (b[1] | c1) y0 = r0;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
