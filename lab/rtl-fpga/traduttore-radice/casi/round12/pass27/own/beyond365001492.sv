//C clk=2
module case_365001492(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);
wire [2:0] n0 = 3'd2;
wire signed [2:0] n1 = 3'd2;
wire [2:0] n2 = 3'd0;
logic [4:0] v0; always_ff @(posedge clk) v0 <= w >> c;
wire [2:4] v1; assign v1 = 65'd91;
localparam logic signed [32:0] v2 = 33'h65760fb3;
logic [65:2] v3; always_ff @(posedge clk) v3 <= v0;
assign o = (v1[4 +: 2] < v0[n1]);
always_ff @(posedge clk) p <= v2[(n0 + n1)];
always_comb if (n0) q = (5 * v3[(65 + n2) +: 1]); else q = v3[1];
endmodule
