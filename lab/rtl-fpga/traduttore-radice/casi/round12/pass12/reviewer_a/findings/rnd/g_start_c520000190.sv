module c520000190(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 14;
 logic [3:0] r1;
 logic [3:0] r2;
 logic [3:0] r3 = 4;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = f(9); end
 wire [3:0] w = r0 | r0; wire c0 = w[1]; wire c1 = c0 ^ r3[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= r3 ^ b;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 3; else y0 <= w;
 always @(c0) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r3;
endmodule
