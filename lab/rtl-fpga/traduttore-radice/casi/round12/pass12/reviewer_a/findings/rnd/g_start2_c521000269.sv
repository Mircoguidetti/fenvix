module c521000269(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 2;
 logic [3:0] r1;
 logic [3:0] r2 = 0;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = f(6); end
 initial begin r2 = r0 + 3; for (int i = 0; i < 4; i++) r2[i] = i[1]; end
 initial begin r2 = f(7); r1 = 4; r0 = 5; end
 wire [3:0] w = r1 + 4'd3; wire c0 = w == 7; wire c1 = c0 ^ r0[1];
 always @(posedge clk) r0 <= a;
 always_ff @(posedge c0) y0 <= r0 + b;
 always @(w) y1 = w ^ y1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r1 + b;
endmodule
