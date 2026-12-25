module c520000021(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 12;
 logic [3:0] r1 = 4;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r1[0]) r0 = f(2); end
 wire [3:0] w = r0 + r1; wire c0 = r0 < r0; wire c1 = ~c0;
 always @(negedge clk) r0 <= a;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 11; else y0 <= w;
 always @(c0 or c1) y1 = r1 + b;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r1 + b;
endmodule
