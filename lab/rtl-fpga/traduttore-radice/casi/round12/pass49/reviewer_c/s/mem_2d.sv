//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] m [4][8]; always_ff @(posedge clk) begin if (e) m[s[1:0]][t] <= a; y <= m[t[1:0]][s]; end assign z = 0;
endmodule
