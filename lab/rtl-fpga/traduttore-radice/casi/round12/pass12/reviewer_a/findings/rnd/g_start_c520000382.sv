module c520000382(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin if (r2[1]) r1 = r2 + 3; end
 initial begin r2 = f(7); end
 initial begin r1 = 4; end
 wire [3:0] w = r2 ^ 4'd3; wire c0 = r1 < r1; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= b[0] ? r0 : a;
 always_ff @(negedge c0) y0 <= w;
 always_latch if (c1) y1 = y1 ^ y1 ^ r2;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + w;
endmodule
