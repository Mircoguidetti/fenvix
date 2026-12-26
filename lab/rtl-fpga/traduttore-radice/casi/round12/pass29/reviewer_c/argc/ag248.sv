module subag248 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin g = x[p -: 4]; if (q == 3) g = q ** $signed(p); end endfunction
 function automatic logic [69:0] f(input signed [69:0] x, input [6:0] p, input signed [7:0] q); begin f = 0; for (int j = 0; j < 4; j++) f = f ^ (q ** $signed((p + j))); f = f + g(x, q, 8'hff); end endfunction
 wire [6:0] P = TP + 7'(c & ~c); wire [7:0] Q = d[7:0];
 assign y = f(a, p, Q) ^ f(a ^ r, P, Tq);
 always_ff @(posedge clk) r <= f(a ^ r, 7'd67, Tq);
endmodule
module ag248(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0);
 subag248 #(.TP(67), .TQ(3)) u0(.clk, .c, .a(a), .d, .p(7'd67), .q(d[15:8]), .r(r0), .y(y0));
endmodule
