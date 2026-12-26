//N
module case_1633002219(input signed [31:0] a, input signed [31:0] b, input [31:0] c, input signed [15:0] d, input [15:0] e, input signed [47:0] f, input signed [2:0] g, input [2:0] h, input signed [63:0] k, input [63:0] l, output logic signed [69:0] o0, output logic [7:0] o1, output logic signed [69:0] o2, output logic signed [63:0] o3, output logic [7:0] o4, output logic [31:0] o5);
always_comb begin o0 = d; o0 = h; end
assign o1 = (l[63:0] % (h[1 +: 2] | 1));
always_comb begin o2 = (b << 2); o2 -= h; end
assign o3 = (8'(k) <<< h);
always_comb begin o4 = 32'($signed(a)); o4 -= e; end
always_comb begin o5 = ($unsigned(e) | e[1 +: 2]); o5 ^= e; end
endmodule
