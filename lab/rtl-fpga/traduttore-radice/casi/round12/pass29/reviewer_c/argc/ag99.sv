module subag99 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin g = 0; for (int j = 0; j < 2; j++) g = g ^ (x[(p + j)]); end endfunction
 function automatic logic [69:0] f(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin f = q ** $signed(p); f = f + g(x, 7'd47, p); if (q == 1) f = (x >> p) ^ q; end endfunction
 wire [6:0] P = TP; wire [7:0] Q = 8'd69;
 assign y = f(r, 7'd67, Q) ^ g(a ^ r, P, q);
 always_ff @(posedge clk) if (c) r <= f(a ^ r, p, Q); else r <= f(a, P, Q);
endmodule
module ag99(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag99 #(.TP(67), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd67), .q(d[15:8]), .r(r0), .y(y0));
 subag99 #(.TP(72), .TQ(255)) u1(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd255), .r(r1), .y(y1));
 subag99 #(.TP(67), .TQ(1)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
