module w4(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 wire [15:0] s = {a, b}; wire on = s != 16'hffff && s != 16'h0; always_ff @(posedge clk or negedge on) if (!on) q <= 9; else q <= q + 1; always @(s or i) o = s + i;
endmodule
