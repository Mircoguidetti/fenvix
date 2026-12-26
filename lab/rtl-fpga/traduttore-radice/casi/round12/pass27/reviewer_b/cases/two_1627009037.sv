//N
// round12/pass12/reviewer_a/findings/rnd/g_start_c520000012.sv c520000012
module case_1627009037(input ck_m, input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 1;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r0 = f(13); end
 initial begin r0 = r0 ^ 2; end
 wire [3:0] w = r0 | a; wire c0 = r1 < r1; wire c1 = ~c0;
 always @(posedge ck_m) r0 <= b[0] ? r0 : a;
 always_latch if (a[0] & c0) y0 = r0;
 always @(posedge c1) y1 = y1 + 1;
 assign y2 = y0 ^ y1 ^ w; always_ff @(posedge clk) y3 <= y3 + r1 + b;
endmodule

