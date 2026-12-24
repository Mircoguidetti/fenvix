//C clk=2
module v_auto(input clk, input [7:0] d, output reg [7:0] y, output reg [7:0] z); always @(posedge clk) begin : b automatic logic [7:0] t; for (int i = 0; i < 3; i++) begin automatic logic [7:0] u; if (d[i]) u = d + i; t = t + u; end y <= t; end always @(posedge clk) begin : c reg [7:0] s; if (d[7]) s = d; z <= s; end endmodule
