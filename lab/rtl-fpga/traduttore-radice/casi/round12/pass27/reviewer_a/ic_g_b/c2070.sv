//C clk=2
module c2070(input clk, input signed [64:0] a0, input signed [69:0] a1, input [1:0] a2, input signed [62:0] a3, input signed [4:0] a4, input [4:0] a5, output logic [14:0] o0, output logic signed [16:0] o1, output logic [69:0] o2, output logic [95:0] o3, output logic [127:0] o4, output logic [16:0] o5, output logic [63:0] o6);
wire [2:0] w0 = a4 * a4;
wire [47:0] w1 = a2 * a0;
wire [64:0] w2 = a5 >> a1;
always_comb if (($signed(w0) <<< {a0, a2})) o0 = ((w0 || 1'b1) <<< 2); else o0 = w0;
always_ff @(posedge clk) o1 <= (((a3 * 32'hffffffff) || w2) & ($unsigned(w2) - (33'h1ffffffff >>> a4)));
always_comb case ((64'h8000000000000000 | a1)) 0: o2 = ((w1 - 0) >>> 37); a4: o2 = (w0 * 0); default: o2 = (64'd2 ** a4); endcase
always_comb if (16'((2 ** $unsigned(a0)))) o3 = ((!w1 ? a0 : a2) >> 10); else o3 = (!w0 ? &(a1) : 8'(w2));
assign o4 = (w1 * ((w0 + a0) & {a4, w2}));
always_comb if (((a5 >>> a4) * $countones(a5))) o5 = ((a1 <<< a5) | (64'd2 << a1)); else o5 = ((a3 || w1) - (8'sd5 >>> 56));
always_ff @(posedge clk) o6 <= (32'((2 ** 3)) * ((8'sd5 + w1) * (!a2 ? 40'd7 : a0)));
endmodule
