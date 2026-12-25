module a6(input clk, input [7:0] a, input e, output logic [7:0] q, z); reg [7:0] tmp;
 always @(posedge clk) begin if (e) begin tmp = a + 1; q <= tmp; end end always @* begin z = 0; if (!e) begin : b reg [7:0] u; u = a; z = u + q; end end endmodule
