//N
// round12/pass12/reviewer_a/findings/rnd/g_start_c520000271.sv c520000271
module case_1627009005(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output [3:0] y2, output logic [3:0] y3);
 logic [3:0] r0;
 logic [3:0] r1 = 7;
 logic [3:0] r2 = 0;
 logic [3:0] r3;
 function automatic [3:0] f(input [3:0] x); if (x > 7) return x - 3; return x ^ 5; endfunction
 initial begin r3 = r0 ^ 2; end
 wire [3:0] w = r3 + 4'd3; wire c0 = w == 0; wire c1 = ~c0;
 always @(posedge clk) r0 <= clk + 1;
 always_latch if (!clk)  r1 <= r3 ^ b;
 always_latch if (b[1] | c1) y0 = r1 + b;
 always @(c0) y1 = r3;
 assign y2 = y0 ^ y1 ^ w; always_ff @(negedge c0) y3 <= y3 + r2 ^ b;
endmodule

