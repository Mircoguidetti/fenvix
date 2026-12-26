module subag40 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input [99:0] x, input [6:0] p, input [7:0] q); begin g = 0; for (int j = 0; j < 3; j++) g = g ^ (x[(p + j)]); end endfunction
 function automatic logic [99:0] f(input [99:0] x, input [6:0] p, input [7:0] q); begin f = x[p +: 2]; f = f + g(x + 1, p + 1, q - 1); end endfunction
 wire [6:0] P = TP; wire [7:0] Q = TQ;
 assign y = f(r, P, Tq) ^ g(r, P, Q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= f(a, P, q); 1: r <= g(a, p, Tq); default: r <= a; endcase
endmodule
module ag40(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1);
 subag40 #(.TP(99), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(d[6:0]), .q(8'd0), .r(r0), .y(y0));
 subag40 #(.TP(99), .TQ(3)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd3), .r(r1), .y(y1));
endmodule
