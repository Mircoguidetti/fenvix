module c521000211(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 3; r0 = r1 + 2; end
 initial begin if (r0[2]) r1 = r1 + 1; if (r0[0]) r0 = f(0); end
 initial begin if (r0[0]) r0 = 10; r0 = 7; end
 wire [3:0] w = r0 + r1; wire c0 = |r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= r1 ^ b;
 always @(negedge clk) r1 <= b[0] ? r1 : a;
 always_latch if (a[0] & c0) y0 = r0;
 always @(c0) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + a;
endmodule
