module c521000309(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 10;
 logic [3:0] r1 = 12;
 logic [3:0] r2 = 8;
 logic [3:0] r3 = 11;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = r1 + 1; r0 = 4; end
 wire [3:0] w = r0 + r2; wire c0 = w == 10; wire c1 = r3[3];
 always @(posedge clk) r0 <= r0 + 1;
 always_ff @(posedge c0) y0 <= a;
 always_comb begin y1 = r3; if (c1) y1 = y1 + 1; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1;
endmodule
