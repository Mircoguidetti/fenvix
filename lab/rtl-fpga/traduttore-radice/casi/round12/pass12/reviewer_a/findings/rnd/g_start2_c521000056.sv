module c521000056(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0 = 1;
 logic [3:0] r1 = 9;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r1 = 1; r0 = 11; if (r1[2]) r1 = f(9); end
 wire [3:0] w = r1 + a; wire c0 = r0 < r1; wire c1 = r0[0];
 always @(negedge clk) r0 <= a;
 always_ff @(posedge clk or posedge c1) if (c1) y0 <= 4; else y0 <= r0;
 always_comb begin y1 = a; if (c1) y1 = y1 + 2; end
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r0;
endmodule
