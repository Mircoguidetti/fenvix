module subag132 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); int z; begin g = x[p +: 4]; if (q == 0) g = x % q; end endfunction
 function automatic logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); begin f = 0; for (int j = 0; j < 2; j++) f = f ^ (q ** $signed((p + j))); f = f + g(x + 1, p, q - 1); if (q == 2) f = m[p] + q; end endfunction
 logic [6:0] P = 7'd70; logic [7:0] Q; always_comb Q = 8'd0;
 assign y = g(a, P, Q) ^ g(r, p, Q);
 always_ff @(posedge clk) r <= f(a ^ r, Tp, Q);
endmodule
module ag132(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag132 #(.TP(72), .TQ(1)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(d[15:8]), .r(r0), .y(y0));
 subag132 #(.TP(1), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd1), .r(r1), .y(y1));
 subag132 #(.TP(69), .TQ(1)) u2(.clk, .c, .a(a ^ d), .d, .p(7'd69), .q(8'd1), .r(r2), .y(y2));
endmodule
