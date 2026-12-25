module b7(input clk, input [7:0] a, output logic [7:0] q, r); always @* begin q = r; q[0] = a[0]; end always @(posedge clk) begin r = r + a; r[7:4] = q[3:0]; end endmodule
