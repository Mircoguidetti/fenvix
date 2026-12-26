module subag227 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [69:0] g(input signed [69:0] x, input [6:0] p, input signed [7:0] q); int z; begin g = 0; for (int j = 0; j < 2; j++) g = g ^ (x[(p + j) -: 4]); if (q == 1) g = x[p -: 2]; end endfunction
 function logic [69:0] f(input signed [69:0] x, input [6:0] p, input signed [7:0] q); int z; begin f = x[p +: 2]; end endfunction
 wire [6:0] P = d[6:0]; logic [7:0] Q; always_comb Q = 8'd0;
 assign y = f(a, Tp, Q) ^ g(a, Tp, Q);
 always_ff @(posedge clk) if (c) r <= f(a ^ r, P, Tq); else r <= f(r, 7'd70, Tq);
endmodule
module ag227(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag227 #(.TP(70), .TQ(255)) u0(.clk, .c, .a(a), .d, .p(7'd70), .q(d[15:8]), .r(r0), .y(y0));
 subag227 #(.TP(67), .TQ(3)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
 subag227 #(.TP(1), .TQ(0)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r2), .y(y2));
endmodule
