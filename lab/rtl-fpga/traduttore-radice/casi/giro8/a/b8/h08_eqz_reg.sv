module h08_eqz_reg(input clk, input [3:0] a, output reg q, r); reg [3:0] t; always @(posedge clk) begin t <= a; q <= t === 4'hz; r <= (t[1:0] !== 2'bz0); end endmodule
