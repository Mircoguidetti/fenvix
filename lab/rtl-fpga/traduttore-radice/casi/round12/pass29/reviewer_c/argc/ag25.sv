module subag25 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [4]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); int z; begin g = 0; for (int j = 0; j < 3; j++) g = g ^ (x[(p + j) +: 4]); end endfunction
 function logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); int z; begin f = 0; for (int j = 0; j < 2; j++) f = f ^ (m[(p + j)] + q); f = f + g(x, p, q - 1); end endfunction
 wire [6:0] P = d[6:0]; wire [7:0] Q = 8'd73;
 assign y = f(a ^ r, P, Q) ^ f(a ^ r, P, q);
 always_ff @(posedge clk) r <= g(r, p, q);
endmodule
module ag25(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0);
 subag25 #(.TP(70), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(7'd70), .q(8'd0), .r(r0), .y(y0));
endmodule
