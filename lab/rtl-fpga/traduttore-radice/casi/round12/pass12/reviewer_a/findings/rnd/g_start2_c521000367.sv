module c521000367(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 13;
 logic [3:0] r2;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin for (int i = 0; i < 4; i++) r0[i] = i[0]; r0 = f(12); r2 = f(1); end
 wire [3:0] w = r0 | 4'd3; wire c0 = w == 4; wire c1 = ~c0;
 always @(negedge clk) r0 <= r2 ^ b;
 always @(posedge clk) r1 <= r1 + 1;
 always @(posedge clk) r2 <= b[0] ? r2 : a;
 always_ff @(negedge c0) y0 <= a;
 always_comb begin y1 = w; if (c1) y1 = y1 + 3; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge c1) y3 <= y3 + r2;
endmodule
