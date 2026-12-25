module c521000328(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 14;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 0; if (r1[0]) r0 = r0 + 3; end
 initial begin r1 = r1 + 2; end
 initial begin r0 = r0 ^ 2; end
 wire [3:0] w = r0 ^ 4'd3; wire c0 = r0[0]; wire c1 = ~c0;
 always @(negedge clk) r0 <= a;
 always_ff @(posedge c0) y0 <= r1 + b;
 always_comb begin y1 = w; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + w;
endmodule
