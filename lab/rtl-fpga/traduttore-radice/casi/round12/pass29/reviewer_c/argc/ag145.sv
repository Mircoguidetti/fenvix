module subag145 #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [69:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [69:0] r, output [69:0] y);
 localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [5]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];
 function automatic logic [69:0] g(input [69:0] x, input [6:0] p, input [7:0] q); begin g = q ** $signed(p); if (q == 1) g = x[p +: 4]; end endfunction
 function automatic logic [69:0] f(input [69:0] x, input [6:0] p, input [7:0] q); begin f = x[p]; f = f + g(x, q, q); end endfunction
 logic [6:0] P = 7'd68; wire [7:0] Q = d[7:0];
 assign y = g(a ^ r, p, Tq) ^ g(a ^ r, P, Q);
 always_ff @(posedge clk) case (d[1:0]) 0: r <= f(a, 7'd0, q); 1: r <= g(a ^ r, 7'd0, q); default: r <= a; endcase
endmodule
module ag145(input clk, input c, input [69:0] a, input [15:0] d, output [69:0] r0, y0, output [69:0] r1, y1);
 subag145 #(.TP(0), .TQ(0)) u0(.clk, .c, .a(a), .d, .p(d[2:0]), .q(8'd0), .r(r0), .y(y0));
 subag145 #(.TP(100), .TQ(3)) u1(.clk, .c, .a(a ^ d), .d, .p(d[2:0]), .q(8'd0), .r(r1), .y(y1));
endmodule
