module h8(input clk, input a, b, output logic x, y); initial begin x = 0; y = 1; end always @(posedge clk) begin x <= #1 a; y <= #1 x ^ b; end endmodule
