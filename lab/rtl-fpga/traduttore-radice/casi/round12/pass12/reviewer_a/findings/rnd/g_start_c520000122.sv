module c520000122(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1 = 13;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r1[2]) r0 = r0 + 2; r1 = r0 + 2; end
 wire [3:0] w = r0 & r0; wire c0 = r0[0]; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge c0) y0 <= w;
 always @(c0 or c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + a;
endmodule
