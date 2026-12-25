module c521000101(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 12;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r1[i] = i[1]; r0 = 6; for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 initial begin r1 = 7; if (r1[2]) r0 = r1 + 2; end
 initial begin r0 = 8; r0 = f(14); r0 = 3; end
 wire [3:0] w = r1 ^ r1; wire c0 = r1[0]; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always_ff @(negedge c0) y0 <= w;
 always_comb begin y1 = a; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r0;
endmodule
