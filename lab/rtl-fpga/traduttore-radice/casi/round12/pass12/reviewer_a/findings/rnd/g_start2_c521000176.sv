module c521000176(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 11;
 logic [3:0] r1 = 6;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 15; end
 initial begin if (r0[3]) r0 = r0 ^ 1; r1 = r0 ^ 1; end
 initial begin r1 = 11; r0 = 11; end
 wire [3:0] w = r2 + r2; wire c0 = w == 14; wire c1 = ~c0;
 always @(negedge clk) r0 <= a;
 always @(posedge clk) r1 <= r0 ^ b;
 always_latch if (a[0] & c0) y0 = r1 + b;
 always_comb begin y1 = a; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r1;
endmodule
