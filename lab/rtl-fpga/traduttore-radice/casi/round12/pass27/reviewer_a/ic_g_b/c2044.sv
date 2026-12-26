//C clk=2
module c2044(input clk, input [14:0] a0, input [95:0] a1, input signed [6:0] a2, input [69:0] a3, input [69:0] a4, input signed [14:0] a5, output logic [47:0] o0, output logic [99:0] o1, output logic [62:0] o2, output logic [62:0] o3, output logic [39:0] o4, output logic [64:0] o5, output logic [16:0] o6);
wire signed [47:0] w0 = a4 + a5;
wire signed [32:0] w1 = a4 + a1;
wire signed [95:0] w2 = a3 * a3;
always_comb if (a1) o0 = 100'((a2 ^ w0)); else o0 = $unsigned((a2 & a4));
assign o1 = ((32'(1) + (a5 * a0)) << w2);
always_comb if ($unsigned($countones(a2))) o2 = ((!a4 ? 8'sd5 : a2) >> a2); else o2 = {a2, w0};
always_ff @(posedge clk) o3 <= (((a5 - a0) >>> a2) >>> 0);
assign o4 = (((a5 && w1) * a0) | $unsigned((33'h1ffffffff & a0)));
always_comb case ({4{a5}}) 32'hffffffff: o5 = ((8'sd5 << a2) >> a2); w1: o5 = (a3 | a2); default: o5 = ((33'h1ffffffff + -1) <= (w1 && 40'd7)); endcase
always_ff @(posedge clk) o6 <= (((a1 >> a2) * (a3 * w2)) | ({4{a3}} * (|w1 ? w2 : -1)));
endmodule
