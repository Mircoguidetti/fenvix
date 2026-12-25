module c521000073(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = f(4); end
 initial begin if (r1[3]) r1 = r1 ^ 3; end
 initial begin r1 = f(8); end
 wire [3:0] w = r0 ^ r1; wire c0 = w[3]; wire c1 = ~c0;
 always @(posedge clk) r0 <= r0 ^ b;
 always_ff @(negedge c0) y0 <= w;
 always_comb begin y1 = w; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r0;
endmodule
