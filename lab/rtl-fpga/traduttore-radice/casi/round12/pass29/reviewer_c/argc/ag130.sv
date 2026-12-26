module subag130 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin g = q ** $signed(p); if (q == 1) g = (x >> p) ^ q; end endfunction
 function automatic logic [69:0] f(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin f = m[p] + q; f = f + g(x, p, 8'hff); if (q == 2) f = x / q; end endfunction
 wire [6:0] P = 7'd127; wire [7:0] Q = 8'd73;
 assign y = f(a ^ r, P, Tq) ^ f(a, P, Q);
 always_ff @(posedge clk) if (c) r <= g(r, P, Tq); else r <= f(a, Tp, Q);
endmodule
module ag130(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag130 #(.TP(67), .TQ(255)) u0(.clk, .c, .a(a), .d, .p(7'd67), .q(8'd255), .r(r0), .y(y0));
 subag130 #(.TP(100), .TQ(1)) u1(.clk, .c, .a(a ^ d), .d, .p(7'd100), .q(8'd1), .r(r1), .y(y1));
 subag130 #(.TP(70), .TQ(255)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
