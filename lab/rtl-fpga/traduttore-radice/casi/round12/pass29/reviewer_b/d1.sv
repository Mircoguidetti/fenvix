//C clk=2
module case_1750030005(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);
wire [2:0] n0 = 3'd1;
wire signed [2:0] n1 = 3'd7;
wire [2:0] n2 = 3'd7;
wire signed [65:2] v0; assign v0 = $signed(a);
logic signed [30:0] v1; always_ff @(posedge clk) v1 <= {3{c}};
localparam logic [32:0] v2 = 33'h1f06c8f14;
assign o = (v0[65] >= {v2[1:0], (c ^ v1[28])});
always_ff @(posedge clk) p <= (v2[0 -: 33] >= n0);
always_comb if ((v0[(61 + n2)] < (0 / v1[62:30]))) q = (v2[32] < (v1[30 +: 2] - v2[3 -: 8])); else q = {v2[c], v2[32 -: 33]};
endmodule

