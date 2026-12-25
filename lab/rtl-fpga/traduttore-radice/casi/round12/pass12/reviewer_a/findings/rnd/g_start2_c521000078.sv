module c521000078(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = f(1); end
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; r0 = f(5); for (int i = 0; i < 4; i++) r0[i] = i[1]; end
 wire [3:0] w = r1 ^ 4'd3; wire c0 = r0 < r1; wire c1 = r1[0];
 always @(negedge clk) r0 <= r0 + 1;
 always_latch if (a[0] & c0) y0 = r0 + b;
 always_latch if (c1) y1 = y1 ^ y1 ^ r1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r0;
endmodule
