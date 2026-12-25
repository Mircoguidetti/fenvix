module c520000107(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 3;
 logic [3:0] r1 = 7;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; r0 = r1 ^ 1; end
 wire [3:0] w = r1 ^ r1; wire c0 = r0[0]; wire c1 = ~c0;
 always @(negedge clk) r0 <= r0 ^ b;
 always_ff @(posedge c0) y0 <= r0 + b;
 always_comb begin y1 = r1; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r1;
endmodule
