module subag88 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); begin g = 0; for (int j = 0; j < 3; j++) g = g ^ (q ** $signed((p + j))); if (q == 0) g = x / q; end endfunction
 function automatic logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); begin f = $signed(x) / $signed(q); f = f + g(x, q, q); if (q == 1) f = q ** $signed(p); end endfunction
 logic [6:0] P = 7'd69; wire [7:0] Q = TQ + 8'(c & ~c);
 assign y = g(a ^ r, P, q) ^ f(r, P, Q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= g(r, 7'd1, Q); 1: r <= g(a ^ r, Tp, Tq); default: r <= a; endcase
endmodule
module ag88(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag88 #(.TP(1), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(d[15:8]), .r(r0), .y(y0));
 subag88 #(.TP(1), .TQ(255)) u1(.clk, .c, .a(a ^ d), .d, .p(7'd1), .q(d[15:8]), .r(r1), .y(y1));
 subag88 #(.TP(0), .TQ(3)) u2(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd0), .r(r2), .y(y2));
endmodule
