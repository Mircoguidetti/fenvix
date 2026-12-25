module c521000172(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1 = 9;
 logic [3:0] r2 = 8;
 logic [3:0] r3 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; end
 wire [3:0] w = r1 + r2; wire c0 = r1[0]; wire c1 = c0 ^ r2[1];
 always @(posedge clk) r0 <= r2 ^ b;
 always_ff @(negedge c0) y0 <= a;
 always @(posedge c1) y1 = r2 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r3;
endmodule
