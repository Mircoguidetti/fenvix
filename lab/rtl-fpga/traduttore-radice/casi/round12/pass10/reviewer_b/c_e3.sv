module e3(input clk, input [7:0] a, b, output logic [7:0] x, y, z, output logic [8:0] w, output logic [7:0] v);
 reg [7:0] t, u; always @(posedge clk) begin t = a ^ b; u = t + 1; t = u & a; x <= t; y <= u; end always @(*) begin : blk reg [8:0] m; m = {1'b0,a}+b; w = m; z = m[8] ? 8'hff : m[7:0]; end
 always @(posedge clk) begin v = v + a; if (v[7]) v = v ^ b; end endmodule
