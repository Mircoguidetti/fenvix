//C clk=2
module case_365001494(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);
wire signed [2:0] n0 = 3'd5;
wire [2:0] n1 = 3'd7;
wire [2:0] n2 = 3'd0;
wire [0:7] v0; assign v0 = 8'd142;
logic [0:2] v1; always_comb if (z) v1 = {3{c}}; else v1 = a + c;
assign o = (v1[2 -: 1] - (v0[7 -: 1] < v0[7 -: 5]));
always_ff @(posedge clk) p <= v0[8 +: 33];
always_comb if ((v0[-1 -: 1] != (0 - v1[3]))) q = (v0[7:9] / (z ? v1[2 +: 1] : v0[3:10])); else q = (v1[a[2:0]] < v1[0:2]);
endmodule
