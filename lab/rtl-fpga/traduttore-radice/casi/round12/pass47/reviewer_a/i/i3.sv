module t(input clk, input [7:0] a, b, input [3:0] i, output logic [7:0] q, output logic [15:0] w, output logic [5:0] z);
// streaming, casts, pattern, assignments in expressions, unions
typedef union packed {logic [15:0] h; logic [1:0][7:0] b; struct packed {logic [3:0] x, y; logic signed [7:0] z;} s;} u_t; u_t u; logic [7:0] v; int n;
always_comb begin u.h = {a, b}; u.b[i[0]] = u.s.z >>> 1; {<<4{v}} = a; {>>{z}} = {b[2:0], a[2:0]}; n = 0; for (int k = 0, m = 7; k < m; k++, m--) if (a[k] == b[m]) n += k * m; end
always_ff @(posedge clk) begin q <= v + 8'(n); w <= u.h ^ {<<8{16'(n)}}; end
endmodule
