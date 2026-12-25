module c521000278(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 10;
 logic [3:0] r1 = 12;
 logic [3:0] r2 = 3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = r1 + 1; end
 initial begin r1 = r0 + 3; r1 = f(7); end
 initial begin if (r2[0]) r0 = 11; for (int i = 0; i < 4; i++) r2[i] = i[1]; end
 wire [3:0] w = r1 ^ r2; wire c0 = |r0; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always @(posedge clk) r1 <= r1 + 1;
 always_ff @(posedge c0) y0 <= w;
 always_comb begin y1 = w; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + a;
endmodule
