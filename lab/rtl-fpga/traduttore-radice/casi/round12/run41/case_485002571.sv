//C clk=2
module case_485002571(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);
wire signed [2:0] n0 = 3'd6;
wire [2:0] n1 = 3'd2;
wire [2:0] n2 = 3'd1;
wire [64:0] v0; assign v0 = a << 3;
logic [69:0] v1; always_ff @(posedge clk) v1 <= a + c;
logic signed [32:0] v2; always_comb if (z) v2 = a + c; else v2 = a;
assign o = v1[(c + 70) +: 70];
always_ff @(posedge clk) p <= {v2[28 +: 8], (z ? a : {v1[0], v2[7:0]})};
always_comb if (v2[2:0]) q = {v2[33], (v2 * v1[69 -: 70])}; else q = (v0[63 +: 2] % v0[64 -: 33]);
endmodule
