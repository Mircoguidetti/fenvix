module c521000130(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 14;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 12; for (int i = 0; i < 4; i++) r1[i] = i[0]; end
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; end
 initial begin r0 = r0 + 3; for (int i = 0; i < 4; i++) r1[i] = i[1]; end
 wire [3:0] w = r1 ^ 4'd3; wire c0 = |r1; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 + 1;
 always @(posedge clk) r1 <= r1 + 1;
 always_ff @(negedge c0) y0 <= r0;
 always_comb begin y1 = w; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + r1;
endmodule
