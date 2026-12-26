//C clk=2
module c2073(input clk, input signed [47:0] a0, input signed [63:0] a1, input signed [6:0] a2, input [0:0] a3, input signed [63:0] a4, input [47:0] a5, output logic [14:0] o0, output logic signed [30:0] o1, output logic [127:0] o2, output logic [1:0] o3, output logic [16:0] o4, output logic [0:0] o5, output logic [4:0] o6);
wire signed [39:0] w0 = a5 + a2;
wire [127:0] w1 = a0 >> a5;
wire [63:0] w2 = a4 ^ w0;
always_ff @(posedge clk) o0 <= (((a0 * 3) <<< w1) | (a2 ^ (64'h8000000000000000 & w0)));
assign o1 = {w1, a5};
always_comb case ({2{a1}}) 8'sd5: o2 = ((a4 >>> 2) ^ a4); a5: o2 = (2 ** $unsigned(a3)); default: o2 = (w1 ** a3); endcase
always_comb case (a2) -8'sd3: o3 = (15'(w1) < (&a3 ? a3 : 1)); w0: o3 = (w2 && 32'hffffffff); default: o3 = ((w2 | a0) >> ^(w2)); endcase
assign o4 = (&w2 ? (&a2 ? (1'b1 ** $unsigned(a5)) : 8'(32'hffffffff)) : 64'((a3 <<< w2)));
always_comb case ((w2 ** a3)) 64'd2: o5 = a3; a0: o5 = (|a3 ? w2 : a0); default: o5 = ((40'd7 * 33'h1ffffffff) & (a3 <<< w1)); endcase
always_comb if (a4) o6 = (!a2 ? (a1 | a2) : (a0 ^ 32'hffffffff)); else o6 = {2{a1}};
endmodule
