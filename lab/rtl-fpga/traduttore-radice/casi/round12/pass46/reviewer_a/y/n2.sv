module n2(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 typedef struct packed {logic [3:0] x; logic [2:0][1:0] y;} p_t; p_t [3:0] r; always_ff @(posedge clk) begin r[i[1:0]].y[i[3:2] % 3] <= a[1:0]; r[a[1:0]].x[b[1:0]] <= en; end assign q = r[b[1:0]]; assign o = {r[0].y, r[3].x};
endmodule
