module subag204 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); begin g = $signed(x) / $signed(q); end endfunction
 function automatic logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); begin f = 0; for (int j = 0; j < 2; j++) f = f ^ (q ** $signed((p + j))); f = f + g(x + 1, p + 1, p); if (q == 1) f = x % q; end endfunction
 logic [6:0] P; always_comb P = 7'd68; wire [7:0] Q = TQ + 8'(c & ~c);
 assign y = g(r, Tp, Q) ^ g(r, Tp, Q);
 always_ff @(posedge clk) if (c) r <= f(a ^ r, p, q); else r <= g(r, p, Q);
endmodule
module ag204(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag204 #(.TP(69), .TQ(1)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
 subag204 #(.TP(70), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
 subag204 #(.TP(70), .TQ(0)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
