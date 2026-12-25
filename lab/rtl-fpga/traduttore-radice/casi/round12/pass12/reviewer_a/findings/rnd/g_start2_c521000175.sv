module c521000175(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 6;
 logic [3:0] r1 = 10;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r2[3]) r0 = f(4); for (int i = 0; i < 4; i++) r2[i] = i[0]; end
 wire [3:0] w = r2 ^ r2; wire c0 = |r1; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= r2 ^ b;
 always_ff @(posedge c0) y0 <= r0 + b;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + a;
endmodule
