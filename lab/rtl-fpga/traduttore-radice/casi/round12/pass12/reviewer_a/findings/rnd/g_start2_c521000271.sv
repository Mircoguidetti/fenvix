module c521000271(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 5;
 logic [3:0] r1 = 3;
 logic [3:0] r2 = 10;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 3; r0 = f(5); end
 initial begin r0 = r2 ^ 2; for (int i = 0; i < 4; i++) r1[i] = i[1]; end
 initial begin r0 = f(11); r0 = r2 + 2; end
 wire [3:0] w = r2 + 4'd3; wire c0 = r0[0]; wire c1 = c0 ^ r0[1];
 always @(negedge clk) r0 <= r2 ^ b;
 always_ff @(posedge clk or posedge c1) if (!c1) y0 <= 4; else y0 <= r1;
 always_latch if (c1) y1 = y1 ^ y1 ^ w;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r2;
endmodule
