module gg2(input clk, input [7:0] a, b, output logic [7:0] y, output logic [23:0] z);
 logic [0:7] r; logic [0:3][7:0] p; logic [7:0] q [3:0]; logic [7:0] t [0:3];
 always_ff @(posedge clk) begin r[a[2:0]] <= b[0]; r[0:1] <= b[2:1]; p[a[1:0]] <= b; p[2][3:0] <= a[3:0]; q <= t; {t[0], t[1]} <= {a, b}; t[2:3] <= q[1:0]; end
 assign y = r ^ q[2]; assign z = p[1:3];
endmodule
