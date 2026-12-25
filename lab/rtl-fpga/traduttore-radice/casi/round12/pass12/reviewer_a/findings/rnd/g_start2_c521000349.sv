module c521000349(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1 = 11;
 logic [3:0] r2;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 14; if (r0[1]) r0 = 6; end
 wire [3:0] w = r3 | r1; wire c0 = w == 0; wire c1 = c0 ^ r2[1];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= b[0] ? r1 : a;
 always @(negedge clk) r2 <= b[0] ? r2 : a;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 14; else y0 <= r3;
 always_comb begin y1 = w; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + w;
endmodule
