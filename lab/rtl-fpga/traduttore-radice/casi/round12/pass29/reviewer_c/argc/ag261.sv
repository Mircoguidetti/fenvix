module subag261 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [16]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); begin g = 0; for (int j = 0; j < 4; j++) g = g ^ (x[(p + j)]); end endfunction
 function automatic logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); begin f = 0; for (int j = 0; j < 2; j++) f = f ^ (x[(p + j) -: 4]); f = f + g(x, p, p); end endfunction
 wire [6:0] P = d[6:0]; wire [7:0] Q = d[7:0];
 assign y = f(r, P, q) ^ f(r, Tp, Q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= f(a, 7'd72, Q); 1: r <= g(a ^ r, Tp, Q); default: r <= a; endcase
endmodule
module ag261(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1, output [69:0] r2, y2);
 subag261 #(.TP(72), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd72), .q(d[15:8]), .r(r0), .y(y0));
 subag261 #(.TP(100), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[6:0]), .q(8'd0), .r(r1), .y(y1));
 subag261 #(.TP(67), .TQ(3)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd3), .r(r2), .y(y2));
endmodule
