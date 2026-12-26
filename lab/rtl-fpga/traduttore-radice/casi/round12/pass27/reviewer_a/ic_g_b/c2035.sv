//C clk=2
module c2035(input clk, input signed [7:0] a0, input signed [7:0] a1, input signed [63:0] a2, input [63:0] a3, input signed [2:0] a4, input signed [95:0] a5, output logic signed [1:0] o0, output logic signed [69:0] o1, output logic [69:0] o2, output logic [16:0] o3, output logic [47:0] o4, output logic signed [2:0] o5, output logic signed [2:0] o6);
wire signed [8:0] w0 = a5 + a1;
wire signed [16:0] w1 = a1 * a2;
wire [16:0] w2 = w0 ^ a4;
always_comb case ((a0 <= a2)) -8'sd3: o0 = ((a2 | 0) ^ {w0, w2}); a2: o0 = (a4 & 2); default: o0 = (w1 - (w0 - -1)); endcase
assign o1 = (((64'd2 || a4) - $signed(a5)) << 58);
always_comb if ((|w0 ? $countones(a0) : (^a3 ? w2 : 3))) o2 = ((a5 || 33'h1ffffffff) - (w2 - a4)); else o2 = w0[0:0];
always_ff @(posedge clk) o3 <= (((a1 << a1) - (a5 & w0)) > ((a1 >>> 64'd2) <<< 20));
always_comb case ({4{w1}}) 1: o4 = $countones(w0); a0: o4 = (2 <<< w0); default: o4 = {4{a4}}; endcase
always_comb if ({a3, a0}) o5 = ((!a3 ? w1 : 32'hffffffff) >> a1); else o5 = (a0[7:4] + $unsigned(3));
always_ff @(posedge clk) o6 <= (((a4 >= w1) == (w1 + w0)) * ((|a5 ? a1 : a1) & (0 ^ a2)));
endmodule
