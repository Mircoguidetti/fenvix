module c521000254(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 0;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = 3; end
 initial begin r2 = r2 ^ 2; end
 wire [3:0] w = r2 | a; wire c0 = w == 15; wire c1 = ~c0;
 always @(posedge clk) r0 <= a;
 always @(negedge clk) r1 <= a;
 always_ff @(posedge c0) y0 <= w;
 always @(w) y1 = w;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r2;
endmodule
