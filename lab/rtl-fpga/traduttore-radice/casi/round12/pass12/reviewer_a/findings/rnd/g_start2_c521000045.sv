module c521000045(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 9;
 logic [3:0] r1;
 logic [3:0] r2 = 10;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = r0 + 2; end
 initial begin if (r1[2]) r1 = r2 + 3; r1 = 2; end
 initial begin r1 = 6; end
 wire [3:0] w = r2 ^ 4'd3; wire c0 = r0[0]; wire c1 = r2[0];
 always @(posedge clk) r0 <= r1 ^ b;
 always @(posedge clk) r1 <= r1 + 1;
 always @(posedge clk) r2 <= r2 + 1;
 always_ff @(posedge c0) y0 <= r2;
 always @(w) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(edge c1) y3 <= y3 + r2 + b;
endmodule
