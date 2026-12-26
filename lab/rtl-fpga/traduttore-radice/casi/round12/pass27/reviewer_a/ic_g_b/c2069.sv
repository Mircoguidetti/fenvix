//C clk=2
module c2069(input clk, input [2:0] a0, input signed [30:0] a1, input [63:0] a2, input signed [14:0] a3, input [0:0] a4, input [8:0] a5, output logic [63:0] o0, output logic signed [47:0] o1, output logic [15:0] o2, output logic [14:0] o3, output logic [127:0] o4, output logic [99:0] o5, output logic [62:0] o6);
wire signed [0:0] w0 = a3 ^ a4;
wire signed [16:0] w1 = a4 + a3;
wire [6:0] w2 = w0 + a1;
always_comb case ((w0 & a3)) -8'sd3: o0 = {1{w2}}; w2: o0 = (a1 > 33'h1ffffffff); default: o0 = ($signed(a2) << ~(a0)); endcase
always_comb case ({3{a2}}) 0: o1 = ((a3 - a0) ^ -(w2)); a1: o1 = (-8'sd3 | a4); default: o1 = ((w1 << a5) ^ (64'd2 ** a0)); endcase
always_comb if (((a0 + a4) - (a2 ^ w2))) o2 = 3'(128'(a3)); else o2 = ((w2 & a4) <<< w2);
assign o3 = (~(&(40'd7)) ^ {2{a1}});
always_comb if (($unsigned(a3) || (a0 + 1))) o4 = ((a5 ^ w2) & (w0 * w2)); else o4 = ((a3 ** w2) + 15'(a4));
assign o5 = ((15'(a2) >>> a1) || (w1[15:1] | (-1 - a2)));
always_comb case ({3{a2}}) 1'b1: o6 = ((w1 >> a1) <= ~(w1)); w1: o6 = $countones(a3); default: o6 = w0; endcase
endmodule
