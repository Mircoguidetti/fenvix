//C clk=2
module c2071(input clk, input [47:0] a0, input signed [69:0] a1, input signed [31:0] a2, input [4:0] a3, input [4:0] a4, input signed [127:0] a5, output logic signed [2:0] o0, output logic [0:0] o1, output logic [30:0] o2, output logic [14:0] o3, output logic signed [39:0] o4, output logic [14:0] o5, output logic [99:0] o6);
wire [15:0] w0 = a4 * a2;
wire [31:0] w1 = a2 ^ a3;
wire signed [2:0] w2 = w1 * a0;
always_comb if (a3) o0 = ((|w0 ? a5 : a4) - (a4 <<< a1)); else o0 = ((a2 <= a3) & $signed(w1));
assign o1 = (((w1 << w0) >>> a2) - ((0 >> a3) != (w0 + a2)));
always_ff @(posedge clk) o2 <= {w0, a1};
always_ff @(posedge clk) o3 <= a5;
always_comb if (($countones(w1) | (2 ** a2))) o4 = ($signed(w0) >> (&w2 ? a3 : a5)); else o4 = 100'({w2, a3});
always_ff @(posedge clk) o5 <= (^a5 ? ({1{a2}} ? (a3 - a2) : {2{w2}}) : {2{w1}});
always_comb if (((w2 ** a1) * 1'(a3))) o6 = ((w2 >>> w1) <<< a1); else o6 = (a1 ** w1);
endmodule
