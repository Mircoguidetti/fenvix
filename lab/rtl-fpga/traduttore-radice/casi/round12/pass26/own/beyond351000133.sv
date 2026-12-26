//C clk=2
module case_351000133(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);
wire [2:0] n0 = 3'd2;
wire [2:0] n1 = 3'd4;
wire [2:0] n2 = 3'd7;
localparam logic signed [0:7] v0 = 8'hfe;
wire signed [31:0] v1; assign v1 = w >> c;
wire [7:0] v2; assign v2 = 90'd189;
assign o = |(v0[n2 * 8]);
always_ff @(posedge clk) p <= (v0[(1 - n0)] < (v0 / (v0[-1] & v1[39:32])));
always_comb if ((v2[n1 +: 8] | a)) q = v2; else q = (v2[8 -: 33] & v1[3 -: 8]);
endmodule
