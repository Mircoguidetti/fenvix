module c521000081(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r1[1]) r1 = f(8); if (r1[1]) r1 = 2; end
 initial begin r1 = 12; r0 = 1; end
 initial begin r0 = 11; if (r0[3]) r0 = 6; end
 wire [3:0] w = r1 & a; wire c0 = r0 < r1; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always_ff @(posedge clk or negedge c1) if (!c1) y0 <= 9; else y0 <= r0;
 always @(c0 or c1) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + w;
endmodule
