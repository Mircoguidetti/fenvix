module c520000208(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 15;
 logic [3:0] r2 = 13;
 logic [3:0] r3 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 4; r1 = f(5); end
 wire [3:0] w = r1 & r0; wire c0 = r1[0]; wire c1 = c0 ^ r3[1];
 always @(negedge clk) r0 <= b[0] ? r0 : a;
 always @(posedge clk) r1 <= r3 ^ b;
 always @(negedge clk) r2 <= a;
 always @(posedge clk) r3 <= b[0] ? r3 : a;
 always_ff @(negedge c0) y0 <= r3;
 always_comb begin y1 = r0; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c0) y3 <= y3 + a;
endmodule
