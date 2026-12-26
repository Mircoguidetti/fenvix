module subag35 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [63:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [63:0] r, output [63:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [16]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [63:0] g(input [63:0] x, input [6:0] p, input [7:0] q); int z; begin g = x[p]; end endfunction
 function automatic logic [63:0] f(input [63:0] x, input [6:0] p, input [7:0] q); begin f = x[p]; end endfunction
 logic [6:0] P = 7'd0; wire [7:0] Q = TQ;
 assign y = g(a, P, Q) ^ g(a, P, Tq);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= g(r, p, q); 1: r <= f(r, 7'd100, q); default: r <= a; endcase
endmodule
module ag35(input clk, input c, input [63:0] a, input [15:0] d, output [63:0] r0, y0, output [63:0] r1, y1, output [63:0] r2, y2);
 subag35 #(.TP(100), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(7'd100), .q(8'd3), .r(r0), .y(y0));
 subag35 #(.TP(0), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r1), .y(y1));
 subag35 #(.TP(63), .TQ(0)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
