module c521000346(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 5;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[1]; end
 initial begin r0 = f(0); r0 = 4; end
 wire [3:0] w = r1 & a; wire c0 = r0 < r1; wire c1 = r1[2];
 always @(posedge clk) r0 <= r0 + 1;
 always @(negedge clk) r1 <= r1 + 1;
 always_ff @(posedge clk or negedge c1) if (c1) y0 <= 1; else y0 <= r1;
 always_comb begin y1 = r0 + b; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1;
endmodule
