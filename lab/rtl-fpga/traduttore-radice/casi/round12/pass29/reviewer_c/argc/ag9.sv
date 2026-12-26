module subag9 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [99:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [99:0] r, output [99:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [99:0] g(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin g = 0; for (int j = 0; j < 4; j++) g = g ^ (q ** $signed((p + j))); end endfunction
 function automatic logic [99:0] f(input signed [99:0] x, input [6:0] p, input signed [7:0] q); begin f = $signed(x) / $signed(q); end endfunction
 logic [6:0] P = 7'd99; logic [7:0] Q = 8'd0;
 assign y = g(a, P, q) ^ f(r, P, q);
 always_ff @(posedge clk) if (c) r <= f(r, P, q); else r <= g(a, P, Q);
endmodule
module ag9(input clk, input c, input [99:0] a, input [15:0] d, output [99:0] r0, y0);
 subag9 #(.TP(97), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd97), .q(8'd0), .r(r0), .y(y0));
endmodule
