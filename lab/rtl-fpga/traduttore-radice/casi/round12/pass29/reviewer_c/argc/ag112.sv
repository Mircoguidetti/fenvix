module subag112 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [16]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); int z; begin g = x / q; if (q == 3) g = x[p +: 8]; end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = q ** $signed(p); f = f + g(x, p + 1, 8'hff); end endfunction
 wire [6:0] P = d[6:0]; wire [7:0] Q = 8'd98;
 assign y = f(a, P, Tq) ^ g(a, Tp, q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= f(r, p, Q); 1: r <= f(a ^ r, P, Tq); default: r <= a; endcase
endmodule
module ag112(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0, output [99:0] r1, y1, output [99:0] r2, y2);
 subag112 #(.TP(100), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
 subag112 #(.TP(102), .TQ(0)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
 subag112 #(.TP(100), .TQ(0)) u2(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(d[15:8]), .r(r2), .y(y2));
endmodule
