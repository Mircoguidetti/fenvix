//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] m [4][4]; logic [7:0] r [4]; always_ff @(posedge clk) begin if (e) m[s[1:0]] <= '{a, b, a, b}; r <= m[t[1:0]]; end assign y = r[0]; assign z = {r[3], r[2], r[1], r[0]};
endmodule
