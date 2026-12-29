interface x_i(input clk, input rst); logic [7:0] d, s; always_ff @(posedge clk) if (rst) s <= 0; else s <= s + d; function automatic logic [7:0] get(logic [7:0] k); return s ^ k; endfunction endinterface
module x41(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
x_i u(clk, rst); assign u.d = a; assign q = u.get(b); assign r = u.s;
endmodule
