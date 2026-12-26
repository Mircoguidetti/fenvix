//C clk=2
module c2014(input clk, input [1:0] a0, input [6:0] a1, input [31:0] a2, input [69:0] a3, input [62:0] a4, input signed [95:0] a5, output logic signed [30:0] o0, output logic [2:0] o1, output logic signed [15:0] o2, output logic signed [6:0] o3, output logic [47:0] o4, output logic signed [2:0] o5, output logic [69:0] o6);
wire [6:0] w0 = a2 >> a1;
wire [39:0] w1 = a3 + a0;
wire [30:0] w2 = w0 * a1;
always_comb if (((2 ** w2) ^ {a1, a5})) o0 = ((a2 ** a2) & (w1 & a3)); else o0 = ((2 & w2) * (w0 + a1));
always_comb if ($unsigned((a4 & w2))) o1 = $countones(a3); else o1 = (~(a3) & (^a2 ? a2 : a2));
always_comb case ((a3 && 64'd2)) 33'h1ffffffff: o2 = $signed((w0 ** 3)); w2: o2 = 5'(a2); default: o2 = ((2 ** 2) && (a1 ^ 1'b1)); endcase
always_ff @(posedge clk) o3 <= a3;
assign o4 = (a3[13:0] & ~((a1 | a4)));
always_comb if (&((w1 - 0))) o5 = ((a4 <<< a0) >> a1); else o5 = ($signed(a1) - {a5, w1});
always_comb if (((w2 ^ a0) <<< 40)) o6 = (1'(32'hffffffff) >> a0); else o6 = (&a5 ? (!w2 ? w2 : 2) : (a5 - a4));
endmodule
