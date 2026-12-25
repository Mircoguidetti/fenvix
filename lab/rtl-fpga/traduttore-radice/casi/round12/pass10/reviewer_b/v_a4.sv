module a4(input clk, input [7:0] a, input [1:0] op, output logic [7:0] v[1:3], output logic [6:0] r[2:5], output logic [7:0] w[4], x[2][3]);
 always @(posedge clk) begin case (op) 0: v = '{v[3], v[2], v[1]}; 1: v = '{v[2], v[1], v[3]}; 2: v = '{a, v[1], v[2]}; default: v[2:3] = v[1:2]; endcase end
 always @(posedge clk) begin r = '{r[5], r[4], r[3], 7'(r[2]+a[6:0])}; end always @(posedge clk) begin w[1:3] = w[0:2]; w[0] = a; if (op[0]) w[0:2] = w[1:3]; end always_ff @(posedge clk) begin x[0] <= '{x[1][2], x[1][1], x[1][0]}; x[1] <= '{a, x[0][0], x[0][1]}; end endmodule
