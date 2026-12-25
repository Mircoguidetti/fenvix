module t(input clk, input [7:0] d, output logic [7:0] q); logic [1:0] s; always @(posedge clk) begin s[0] = 0; s[0] = d[0]; end always_ff @(posedge s[0]) q <= d; endmodule
